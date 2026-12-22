export GOOGLE_IDP_ID?=C03jzkjg6
export GOOGLE_SP_ID?=331336665121
export AZURE_TENANT_ID?=e5e9d8fd-e8df-4107-8326-0c228996f7d3
export AZURE_APP_ID_URI?=6a6e00d9-0f77-4cf2-9c68-51c0a4baca11
AWS_ACCOUNT_ID_MASTER=922692570731
export AWS_DEFAULT_REGION=us-east-1
unexport AWS_ACCESS_KEY_ID
unexport AWS_SECRET_ACCESS_KEY

GOOGLE_AUTH_IMAGE=public.ecr.aws/dnxbrasil/oni-sso:latest
AZURE_AUTH_IMAGE=public.ecr.aws/dnxsolutions/docker-aws-azure-ad:latest
AWS_IMAGE=public.ecr.aws/dnxsolutions/aws-v2:2.4.27-dnx1
TERRAFORM_IMAGE=public.ecr.aws/dnxsolutions/terraform:1.2.2-dnx1
TFSEC_IMAGE=aquasec/tfsec:latest
CHECKOV_IMAGE=bridgecrew/checkov

RUN_GOOGLE_AUTH	=docker run -it --rm --env-file=$(HOME)/.env_oni -v $(PWD):/work $(GOOGLE_AUTH_IMAGE) auth-google -i ${GOOGLE_IDP_ID} -s ${GOOGLE_SP_ID} -o env
RUN_AZURE_AUTH  =docker run -it --rm --env-file=.env -v $(PWD)/.env.auth:/work/.env $(AZURE_AUTH_IMAGE)
RUN_AWS         =docker run -i --rm --env-file=.env.auth --env-file=.env -v $(PWD):/work -v $(PWD)/aws-sso-config:/root/.aws/config --entrypoint "" $(AWS_IMAGE)
RUN_TERRAFORM   =docker run -i --rm  -e TF_VAR_WORKSPACE_FILE=$(WORKSPACE) --env-file=.env.auth --env-file=.env -v $(PWD):/work -v /var/run/secrets:/var/run/secrets $(TERRAFORM_IMAGE)
RUN_INFRACOST   =docker run -i --rm -e INFRACOST_API_KEY=PGtuysxpI8pTM4jRqVEjxNXmzE0YD2ug -v $(PWD):/code infracost/infracost
RUN_TFSEC       =docker run --rm -it -v $(PWD):/src $(TFSEC_IMAGE)
RUN_CHECKOV     =docker run -it --rm -v $(PWD):/tf --workdir /tf $(CHECKOV_IMAGE)

env-%: # Check for specific environment variables
	@ if [ "${${*}}" = "" ]; then echo "Environment variable $* not set"; exit 1;fi

.env:
	@cp .env.template .env
	@echo >> .env
	@touch .env.auth
	@touch .env.assume

clean-dotenv:
	@rm -f .env .env.auth

clean-oni-auth:
	@rm -f .env.oni-auth

google-auth: clean-oni-auth .env
	@$(RUN_GOOGLE_AUTH)

dnx-assume: clean-dotenv .env
	$(RUN_GOOGLE_ASSUME)

azure-auth: .env env-AZURE_TENANT_ID env-AZURE_APP_ID_URI
	@echo > .env.auth
	@$(RUN_AZURE_AUTH)

aws-sts: .env
	$(RUN_AWS) aws sts get-caller-identity
.PHONY: aws-sts

init: .env env-WORKSPACE
	@$(RUN_TERRAFORM) init
	@$(RUN_TERRAFORM) workspace new $(WORKSPACE) 2>/dev/null; true # ignore if workspace already exists
	@$(RUN_TERRAFORM) workspace "select" $(WORKSPACE)
.PHONY: init

lint: .env
	@$(RUN_TERRAFORM) fmt --recursive -check=true
.PHONY: lint

validate: .env
	@$(RUN_TERRAFORM) validate
.PHONY: validate

shell: .env
	@docker run -it --rm --env-file=.env.auth --env-file=.env -v $(PWD):/work --entrypoint "/bin/bash" $(TERRAFORM_IMAGE)
.PHONY: shell

apply: .env env-WORKSPACE
	@$(RUN_TERRAFORM) apply .terraform-plan-$(WORKSPACE)
.PHONY: apply

plan: .env env-WORKSPACE
	@$(RUN_TERRAFORM) plan -compact-warnings -out=.terraform-plan-$(WORKSPACE)
.PHONY: plan

show:
	@$(RUN_TERRAFORM) show -json > show.json
.PHONY: show

cost: .env env-WORKSPACE
	@$(RUN_INFRACOST) breakdown --path /code/show.json
.PHONY: cost

tfsec:
	#@$(RUN_TFSEC) . -f html -O src/tfsec.html --config-file src/tfsec.yml
	@$(RUN_TFSEC) . --config-file src/tfsec.yml
.PHONY: tfsec

check_clean:
	@echo "Are you sure you want to delete the files? It's including (terraform files, gsuite xml and git repository) [yes/no] " && read ans && [ $${ans:-N} == yes ]
.PHONY: clean check_clean

clean: check_clean .env
	echo "+++ :system: Cleaning default files"
	rm -rf .terraform terraform.tfstate* terraform.tfstate.d .git ||:

output:
	@$(RUN_TERRAFORM) output -json > output.json
.PHONY: output

aws-sso-configure:
	$(RUN_AWS) aws configure sso
.PHONY: aws-sso-configure

aws-sso-auth: .env env-AWS_SSO_PROFILE
	$(RUN_AWS) bash /opt/scripts/aws-sso.sh > .env.auth
.PHONY: aws-sso-auth
