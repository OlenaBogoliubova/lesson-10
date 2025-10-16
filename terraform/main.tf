terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.6.0"
}

variable "aws_region" {
  description = "The AWS region to deploy resources into."
  type        = string
  # A default value is optional, but highly recommended for convenience.
  # default     = "eu-central-1" # <-- Replace with your desired default region
}

resource "aws_iam_role" "lambda_role" {
  name = "lambda-train-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}


resource "aws_lambda_function" "validate" {
  function_name = "validate-fn"
  filename      = "${path.module}/lambda/validate.zip"
  handler       = "validate.lambda_handler"
  runtime       = "python3.9"
  role          = aws_iam_role.lambda_role.arn
}

resource "aws_lambda_function" "log_metrics" {
  function_name = "log-metrics-fn"
  filename      = "${path.module}/lambda/log_metrics.zip"
  handler       = "log_metrics.lambda_handler"
  runtime       = "python3.9"
  role          = aws_iam_role.lambda_role.arn
}


resource "aws_iam_role" "step_function_role" {
  name = "stepfunction-train-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "states.amazonaws.com"
        }
      }
    ]
  })
}


resource "aws_iam_role_policy" "step_function_policy" {
  name = "stepfunction-lambda-policy"
  role = aws_iam_role.step_function_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "lambda:InvokeFunction"
        ]
        Resource = [
          aws_lambda_function.validate.arn,
          aws_lambda_function.log_metrics.arn
        ]
      }
    ]
  })
}


locals {
  step_definition = jsonencode({
    Comment = "Training pipeline automation"
    StartAt = "Validate"
    States = {
      Validate = {
        Type = "Task"
        Resource = aws_lambda_function.validate.arn
        Next = "LogMetrics"
      }
      LogMetrics = {
        Type = "Task"
        Resource = aws_lambda_function.log_metrics.arn
        End = true
      }
    }
  })
}

resource "aws_sfn_state_machine" "train_pipeline" {
  name     = "train-pipeline"
  role_arn = aws_iam_role.step_function_role.arn
  definition = local.step_definition
}
