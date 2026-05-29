# Implementing an Image Analyzer to Detect Photo Friendliness

This project builds a serverless image analyzer that checks whether a profile photo looks friendly enough for a professional profile. A local Python client sends an image to an Amazon API Gateway endpoint, an AWS Lambda function analyzes the image with Amazon Rekognition, and the API returns a simple result: `Good Profile Photo` or `Bad Profile Photo`.

## Project Goal

The goal is to demonstrate an end-to-end AWS AI workflow:

- Provision cloud infrastructure with Terraform
- Expose a serverless API with Amazon API Gateway
- Run image-analysis logic in AWS Lambda
- Use Amazon Rekognition to detect facial attributes
- Test the deployed API from a local Python script

## Architecture

```mermaid
flowchart LR
    A[Local image] --> B[interact.py]
    B --> C[API Gateway POST /friendly]
    C --> D[AWS Lambda]
    D --> E[Amazon Rekognition DetectFaces]
    E --> D
    D --> C
    C --> B
```

## How It Works

1. The local client reads an image file and encodes it as base64.
2. The client sends the encoded image to the API Gateway endpoint.
3. API Gateway invokes the Lambda function.
4. Lambda sends the image bytes to Amazon Rekognition.
5. Rekognition returns face details such as smile and eye-open status.
6. Lambda returns `Good Profile Photo` when exactly one face is detected, the person is smiling, and their eyes are open. Otherwise, it returns `Bad Profile Photo`.

## Folder Contents

| File | Purpose |
| --- | --- |
| `code/lambda.tf` | Creates the Lambda function, IAM role, logging policy, and Rekognition permissions |
| `code/apigw.tf` | Creates the REST API, `/friendly` endpoint, Lambda integration, deployment, and API output |
| `code/python/rekognition.py` | Lambda handler that analyzes the submitted image |
| `code/interact.py` | Local command-line client used to test the deployed API |
| `code/goodphoto.jpeg` | Sample image expected to pass the analyzer |
| `code/badphoto.png` | Sample image expected to fail the analyzer |

## Deploy

From the `code` folder, run:

```powershell
terraform init
terraform apply
```

Terraform prints an `api_endpoint` output after deployment. Use that full URL when testing the project.

## Test

Install the Python dependency if needed:

```powershell
pip install requests
```

Then send a sample image to the API:

```powershell
python interact.py <api_endpoint> goodphoto.jpeg
python interact.py <api_endpoint> badphoto.png
```

Example result:

```text
Good Profile Photo
```

## AWS Services Used

- Amazon API Gateway
- AWS Lambda
- AWS Identity and Access Management
- Amazon Rekognition
- Amazon CloudWatch Logs

## Cleanup

To avoid ongoing AWS charges, destroy the deployed resources when finished:

```powershell
terraform destroy
```
