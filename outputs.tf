output "runner_private_ips" { value = aws_instance.runners[*].private_ip }
output "runner_instance_ids" { value = aws_instance.runners[*].id }
output "security_group_id" { value = aws_security_group.runners.id }
