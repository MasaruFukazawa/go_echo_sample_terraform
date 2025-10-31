# VPC outputs
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "パブリックサブネットのIDリスト"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "プライベートサブネットのIDリスト"
  value       = aws_subnet.private[*].id
}

output "internet_gateway_id" {
  description = "インターネットゲートウェイID"
  value       = aws_internet_gateway.main.id
}

# ECS outputs
output "ecs_cluster_id" {
  description = "ECSクラスターID"
  value       = aws_ecs_cluster.main.id
}

output "ecs_cluster_name" {
  description = "ECSクラスター名"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ECSクラスターARN"
  value       = aws_ecs_cluster.main.arn
}

output "ecs_service_name" {
  description = "ECSサービス名"
  value       = aws_ecs_service.app.name
}

output "ecs_service_id" {
  description = "ECSサービスID"
  value       = aws_ecs_service.app.id
}

# Security Group outputs
output "ecs_task_security_group_id" {
  description = "ECSタスク用セキュリティグループID"
  value       = aws_security_group.ecs_task.id
}

output "alb_security_group_id" {
  description = "ALB用セキュリティグループID"
  value       = aws_security_group.alb.id
}

# ALB outputs
output "alb_dns_name" {
  description = "ALBのDNS名"
  value       = aws_lb.main.dns_name
}

output "alb_arn" {
  description = "ALBのARN"
  value       = aws_lb.main.arn
}

output "alb_zone_id" {
  description = "ALBのホストゾーンID"
  value       = aws_lb.main.zone_id
}

output "target_group_blue_arn" {
  description = "BlueターゲットグループのARN"
  value       = aws_lb_target_group.blue.arn
}

output "target_group_green_arn" {
  description = "GreenターゲットグループのARN"
  value       = aws_lb_target_group.green.arn
}

# CodeDeploy outputs
output "codedeploy_app_name" {
  description = "CodeDeployアプリケーション名"
  value       = aws_codedeploy_app.main.name
}

output "codedeploy_deployment_group_name" {
  description = "CodeDeployデプロイメントグループ名"
  value       = aws_codedeploy_deployment_group.main.deployment_group_name
}
