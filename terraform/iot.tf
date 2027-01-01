data "aws_iot_endpoint" "data" {
  endpoint_type = "iot:Data-ATS"
}

data "http" "amazon_root_ca" {
  url = "https://www.amazontrust.com/repository/AmazonRootCA1.pem"
}


resource "aws_iot_thing" "truck" {
  name = var.thing_name
}

resource "aws_iot_certificate" "truck" {
  active = true
}

resource "aws_iot_policy" "truck" {
  name = "${var.thing_name}-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "iot:Connect"
        Resource = "arn:aws:iot:${var.aws_region}:${data.aws_caller_identity.current.account_id}:client/*"
      },
      {
        Effect   = "Allow"
        Action   = "iot:Publish"
        Resource = "arn:aws:iot:${var.aws_region}:${data.aws_caller_identity.current.account_id}:topic/sensors/*/telemetry"
      }
    ]
  })
}

resource "aws_iot_policy_attachment" "truck" {
  policy = aws_iot_policy.truck.name
  target = aws_iot_certificate.truck.arn
}

resource "aws_iot_thing_principal_attachment" "truck" {
  thing     = aws_iot_thing.truck.name
  principal = aws_iot_certificate.truck.arn
}



resource "local_sensitive_file" "device_cert" {
  content  = aws_iot_certificate.truck.certificate_pem
  filename = "${var.certs_output_dir}/device.pem.crt"
}

resource "local_sensitive_file" "private_key" {
  content  = aws_iot_certificate.truck.private_key
  filename = "${var.certs_output_dir}/private.pem.key"
}

resource "local_file" "root_ca" {
  content  = data.http.amazon_root_ca.response_body
  filename = "${var.certs_output_dir}/AmazonRootCA1.pem"
}



resource "aws_iam_role" "iot_rule" {
  name = "${var.project_prefix}-iot-rule-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "iot.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "iot_rule" {
  name = "${var.project_prefix}-iot-rule-policy"
  role = aws_iam_role.iot_rule.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "firehose:PutRecord",
          "firehose:PutRecordBatch"
        ]
        Resource = aws_kinesis_firehose_delivery_stream.telemetry.arn
      }
    ]
  })
}

resource "aws_iot_topic_rule" "telemetry" {
  name        = "truck_telemetry_to_firehose"
  enabled     = true
  sql         = <<-SQL
    SELECT
      device_id,
      timestamp,
      temperature_c,
      humidity_pct
    FROM 'sensors/+/telemetry'
  SQL
  sql_version = "2016-03-23"

  firehose {
    delivery_stream_name = aws_kinesis_firehose_delivery_stream.telemetry.name
    role_arn             = aws_iam_role.iot_rule.arn
    separator            = "\n"
  }
}