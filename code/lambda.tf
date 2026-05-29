provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lambda_role" {
  name = "Photo_Friendliness_Analyzer_Lambda_Role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

resource "aws_iam_policy" "lambda_logging_policy" {
  name        = "photo_friendliness_analyzer_lambda_logging"
  path        = "/"
  description = "Allows the Photo Friendliness Analyzer Lambda function to write logs"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "arn:aws:logs:*:*:*",
      "Effect": "Allow"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "attach_logging_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_logging_policy.arn
}

data "aws_iam_policy" "rekognition_read_only" {
  arn = "arn:aws:iam::aws:policy/AmazonRekognitionReadOnlyAccess"
}

resource "aws_iam_role_policy_attachment" "attach_rekognition_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = data.aws_iam_policy.rekognition_read_only.arn
}

data "archive_file" "lambda_package" {
  type        = "zip"
  source_file = "${path.module}/python/rekognition.py"
  output_path = "${path.module}/python/rekognition.zip"
}

resource "aws_lambda_function" "photo_friendliness_analyzer" {
  filename      = data.archive_file.lambda_package.output_path
  function_name = "Photo_Friendliness_Analyzer"
  role          = aws_iam_role.lambda_role.arn
  handler       = "rekognition.lambda_handler"
  runtime       = "python3.13"

  depends_on = [
    aws_iam_role_policy_attachment.attach_logging_policy,
    aws_iam_role_policy_attachment.attach_rekognition_policy
  ]
}
