variable "aws-region" {
  description = "AWS region"
  type        = string
  default     = "eu-central-1"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "dev"
}

variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.9"
}

variable "state_machine_name" {
  description = "Name of the Step Function state machine"
  type        = string
  default     = "ml-train-state-machine"
}