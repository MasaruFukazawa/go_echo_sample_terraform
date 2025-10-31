variable "aws_region" {
  description = "AWSリージョン"
  type        = string
  default     = "ap-northeast-1"
}

variable "project_name" {
  description = "プロジェクト名"
  type        = string
  default     = "go-echo-sample"
}

variable "environment" {
  description = "環境名"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "VPCのCIDRブロック"
  type        = string
  default     = "192.168.0.0/16"
}

variable "availability_zones" {
  description = "使用するアベイラビリティゾーン"
  type        = list(string)
  default     = ["ap-northeast-1a", "ap-northeast-1c"]
}

# ECS Service
variable "ecs_service_desired_count" {
  description = "ECSサービスの希望タスク数"
  type        = number
  default     = 1
}

variable "ecs_task_definition_family" {
  description = "タスク定義のファミリー名"
  type        = string
  default     = "go-echo-sample"
}

# Security Group
variable "allowed_cidr_blocks" {
  description = "ECSタスクへのアクセスを許可するCIDRブロック"
  type        = list(string)
  default     = [] # デフォルトは空（インバウンド無し）
}

# ALB
variable "alb_container_name" {
  description = "ALBが接続するコンテナ名（nginxコンテナ）"
  type        = string
  default     = "nginx"
}

variable "alb_container_port" {
  description = "ALBが接続するコンテナのポート番号"
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "ヘルスチェックのパス"
  type        = string
  default     = "/"
}
