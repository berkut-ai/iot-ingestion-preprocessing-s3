output "iot_endpoint" {
  description = "AWS IoT Core Data-ATS endpoint"
  value       = data.aws_iot_endpoint.data.endpoint_address
}

output "s3_bucket_name" {
  description = "Destination S3 bucket"
  value       = aws_s3_bucket.telemetry.bucket
}

output "firehose_stream_name" {
  description = "Firehose delivery stream name"
  value       = aws_kinesis_firehose_delivery_stream.telemetry.name
}