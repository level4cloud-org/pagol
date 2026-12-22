from datetime import datetime
import sys
import boto3
from pyspark.sql import SparkSession

from botocore.config import Config

my_config = Config(
    region_name='us-east-1',
)

def insert_log(table: str, process_id: str, action: str, result):
    dynamodb = boto3.client('dynamodb', config=my_config)
    JOURNEY_TABLE = table
    Item = {
        "timestamp": {
            "S": datetime.now().isoformat()
        },
        "processId": {
            "S": process_id
        },
        "step": {
            "S": 'emr'
        },
        "action": {
            "S": action
        },
        "result": {
            "S": str(result)
        },
    }
    dynamodb.put_item(TableName=JOURNEY_TABLE, Item=Item)


def mapTransactions(tx):
    if tx.flow != "1":
        return (tx.accountId, -tx.amount)
    else:
        return (tx.accountId, tx.amount)


def calcFinalBalance(row):
    return (row["accountId"], row["planId"], row["taxIdentifier"], float(row["dailyTotal"]) + float(row["balance"]))


def calcPointsPerAccount(row):
    pointsTotal = row["total"] * float(row["conversionFactor"])
    bonusTotal = pointsTotal * float(row["bonusConversion"])
    return (row["taxIdentifier"], row["productActionId"], row["productActionBonusId"], row["pointType"], row["pointTypeBonus"], row["total"], int(pointsTotal), int(bonusTotal))


if __name__ == "__main__":
    day = sys.argv[1]
    processId = sys.argv[2]
    accountsFilename = sys.argv[3]
    transactionFilename = sys.argv[4]
    plansFilename = sys.argv[5]
    bucketOut = sys.argv[6]
    journeyTable = sys.argv[7]

    spark = SparkSession.builder.getOrCreate()

    accountDf = spark.read.csv(f"{accountsFilename}", header=True)
    transactionTempDf = spark.read.csv(f"{transactionFilename}", header=True)
    transactionDf = transactionTempDf.withColumn(
        "amount", transactionTempDf.amount.cast('float'))
    plansDf = spark.read.csv(f"{plansFilename}", header=True)
    insert_log(journeyTable, processId,
               "Grouping transactions dataframe to get consolidated daily balance", True)
    groupedTransactions = transactionDf.rdd.map(lambda t: mapTransactions(t)).toDF(
        ["accountId", "amount"]).groupBy("accountId").sum("amount").withColumnRenamed("sum(amount)", "dailyTotal")
    insert_log(journeyTable, processId,
               "Merging accounts and daily balances dataframes so we can process the actual balance ...", True)
    transactionAccountsDF = accountDf.join(
        groupedTransactions, accountDf.accountId == groupedTransactions.accountId, "inner")
    insert_log(journeyTable, processId, "Calculating final balances ...", True)
    finalBalancesDF = transactionAccountsDF.rdd.map(
        lambda t: calcFinalBalance(t)).toDF(["accountId", "planId", "taxIdentifier", "total"])
    insert_log(journeyTable, processId,
               "Merging balances and plans configration dataframes so we can calculate the yields ...", True)
    completeDF = finalBalancesDF.join(
        plansDf, finalBalancesDF.planId == plansDf.planId, "inner")
    insert_log(journeyTable, processId,
               "Calculating yield for all accounts...", True)
    finalPointsDF = completeDF.rdd.map(lambda t: calcPointsPerAccount(t)).toDF(
        ["taxIdentifier", "productActionId", "productActionBonusId", "pointType", "pointTypeBonus", "totalCash", "points", "pointsBonus"])
    insert_log(journeyTable, processId, "Writing files to bucket", True)
    finalPointsDF.repartition(1).write.format('csv').option(
        'header', 'true').save(day, mode='overwrite')
