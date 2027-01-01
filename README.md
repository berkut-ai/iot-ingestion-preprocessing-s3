# Serverless IoT Telemetry Ingestion Pipeline on AWS

A serverless data ingestion pipeline that streams JSON telemetry from IoT devices over MQTT into **AWS IoT Core**, converts it on the fly into **Apache Parquet** via **Amazon Data Firehose** and **AWS Glue Data Catalog**, and stores partitioned datasets in **Amazon S3**—without custom compute or AWS Lambda functions.

Read full tutorial on:
[AWSBuilderCenter]() | [Dev.to]()

## Architecture

```text
[IoT Device / Python Producer]
        │  MQTT (TLS, JSON)
        ▼
  AWS IoT Core (Topic: sensors/+/telemetry)
        │  IoT Topic Rule (SQL)
        ▼
Amazon Data Firehose (Buffer: 64 MiB / 60s)
        │  Schema lookup & Parquet serialization
        ▼
AWS Glue Data Catalog ──► Amazon S3 (s3://<bucket>/telemetry/year=YYYY/month=MM/day=DD/)
```

### Key Components
* **AWS IoT Core**: Authenticates devices via X.509 certificates and routes messages published to `sensors/+/telemetry` using the Rules Engine.
* **Amazon Data Firehose**: Buffers incoming JSON records (64 MiB / 60 seconds) and converts them into Apache Parquet format before delivery.
* **AWS Glue Data Catalog**: Defines the telemetry schema (`device_id`, `timestamp`, `temperature_c`, `humidity_pct`) used by Firehose for Parquet serialization.
* **Amazon S3**: Stores partitioned Parquet files (`telemetry/year=.../month=.../day=.../`) ready for querying with Amazon Athena.
* **Terraform**: Provisions the complete AWS infrastructure and exports device certificates locally.

## Project Structure

```text
.
├── producer/               # Mock IoT device MQTT publisher script
│   ├── main.py
│   ├── requirements.txt
│   └── .env.example
├── certs/                  # Generated X.509 device certificates & Root CA
└── terraform/              # Infrastructure as Code (S3, Glue, Firehose, IoT Core)
    ├── versions.tf
    ├── variables.tf
    ├── s3.tf
    ├── glue.tf
    ├── firehose.tf
    ├── iot.tf
    └── outputs.tf
```

## Prerequisites

* AWS account with permissions to manage S3, Glue, Firehose, IoT Core, and IAM
* [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
* [AWS CLI](https://aws.amazon.com/cli/) configured with valid credentials
* Python 3.10+

## Deployment & Usage

### 1. Provision Infrastructure with Terraform

```bash
cd terraform
terraform init
terraform apply -var="bucket_name=<your-globally-unique-bucket-name>"
```

Terraform automatically generates and saves `AmazonRootCA1.pem`, `device.pem.crt`, and `private.pem.key` into `certs/`, and outputs the `iot_endpoint`.

### 2. Configure the IoT Producer

Create a `.env` file in the producer directory (or copy `.env.example`) and set your AWS IoT Core Data-ATS endpoint:

```env
ENDPOINT=<your-iot-endpoint>-ats.iot.<region>.amazonaws.com
CLIENT_ID=truck-01
TOPIC=sensors/truck-01/telemetry
CERT_PATH=../certs/device.pem.crt
KEY_PATH=../certs/private.pem.key
CA_PATH=../certs/AmazonRootCA1.pem
```

Install dependencies and run the telemetry simulator:

```bash
cd ../producer
pip install -r requirements.txt
python main.py
```

### 3. Verify Output in S3

Wait ~60 seconds for the Firehose buffer interval to flush, then check your S3 bucket under:

```text
s3://<your-bucket-name>/telemetry/year=YYYY/month=MM/day=DD/
```

## Cleanup

To destroy all created AWS resources and avoid ongoing charges:

```bash
cd terraform
terraform destroy -var="bucket_name=<your-globally-unique-bucket-name>"
```

