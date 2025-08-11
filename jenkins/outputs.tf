output "jenkins_url" {
  value = "http://${aws_instance.jenkins.public_ip}:8080"
}

output "public_ip" {
  value = aws_instance.jenkins.public_ip
}

output "iam_role_arn" {
  value = aws_iam_role.jenkins_eks_admin.arn
}
