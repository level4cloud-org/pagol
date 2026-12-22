resource "aws_iam_role" "aws-step-pagol-datalake-create-cluster" {

  name        = "${var.name}-role"

  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "states.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
POLICY
}

resource "aws_iam_policy" "aws-step-pagol-datalake-create-clusters_policy" {

  name        = "${var.name}-policy"
  description = "Policy for Step Functions"

  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": ${jsonencode(var.policies_permissions)}
}
POLICY
}

resource "aws_iam_role_policy_attachment" "aws-step-pagol-datalake-create-clusters_policy_attachment" {
  
  policy_arn = aws_iam_policy.aws-step-pagol-datalake-create-clusters_policy.arn
  role       = aws_iam_role.aws-step-pagol-datalake-create-cluster.name
}

data "aws_sfn_state_machine_versions" "create-version" {
  
  statemachine_arn = aws_sfn_state_machine.aws-step-pagol-datalake-create-cluster.arn
}

resource "aws_sfn_alias" "aws-step-pagol-datalake-create-cluster_alias" {
  
  name = "LATEST"

  routing_configuration {
    state_machine_version_arn = data.aws_sfn_state_machine_versions.create-version.statemachine_versions[0]
    weight                    = 100
  }

  
  lifecycle {
    ignore_changes = [
      routing_configuration,
    ]
  }
}

resource "aws_sfn_state_machine" "aws-step-pagol-datalake-create-cluster" {

  name     = var.name
  role_arn = aws_iam_role.aws-step-pagol-datalake-create-cluster.arn
  publish  = true
  definition = try(file("${path.module}/definitions/${var.enviroment}/${var.json_name}/${var.json_name}.json"), jsonencode(
      {
        "Comment": "A description of my state machine",
        "StartAt": "Step Functions StartExecution",
        "States": {
          "Step Functions StartExecution": {
            "Type": "Task",
            "Resource": "arn:aws:states:::states:startExecution.sync:2",
            "Parameters": {
              "StateMachineArn": "arn:aws:states:REGION:ACCOUNT_ID:stateMachine:STATE_MACHINE_NAME",
              "Input": {
                "StatePayload": "Hello from Step Functions!",
                "AWS_STEP_FUNCTIONS_STARTED_BY_EXECUTION_ID.$": "$$.Execution.Id"
              }
            },
            "End": true
          }
        }
      }
    ))

  logging_configuration {
    log_destination        = "${var.log_group_arn}"
    include_execution_data = "${var.log_include_execution_data}"
    level                  = "${var.log_level}"
  }

  lifecycle {
    ignore_changes = [
      definition,
    ]
  }
}