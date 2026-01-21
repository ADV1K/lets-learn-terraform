.PHONY: apply aws-server build clean

apply: build
	tflocal apply --auto-approve

aws-server:
		localstack start -d

build:
	zip src/lambda.zip src/lambda.py

clean:
	tflocal destroy --auto-approve
	# rm src/lambda.zip

test:
	# FIX: lambda has error
	# Get the API ID
	API_ID=$(tflocal output -json | jq -r '.api_id.value')
	RES_ID=$(awslocal apigateway get-resources --rest-api-id $API_ID | jq -r '.items[] | select(.path=="/breakfast") | .id')

	# Invoke via awslocal
	awslocal apigateway test-invoke-method \
	  --rest-api-id $API_ID \
	  --resource-id $RES_ID \
	  --http-method GET
