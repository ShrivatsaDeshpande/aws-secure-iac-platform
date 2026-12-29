output "app_public_ip" {
  description = "Public IP of the app instance"
  value       = aws_instance.app.public_ip
}

output "app_url" {
  description = "HTTP URL for the app instance"
  value       = "http://${aws_instance.app.public_ip}"
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket used by the app"
  value       = aws_s3_bucket.app_data.id
}
