resource "aws_glue_catalog_database" "db" {
  name = var.glue_database_name
}

resource "aws_glue_catalog_table" "telemetry" {
  name          = var.glue_table_name
  database_name = aws_glue_catalog_database.db.name
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    classification = "json"
  }

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.telemetry.bucket}/json/"
    input_format  = "org.apache.hadoop.mapred.TextInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"

    ser_de_info {
      serialization_library = "org.openx.data.jsonserde.JsonSerDe"
    }

    columns {
      name = "device_id"
      type = "string"
    }

    columns {
      name = "timestamp"
      type = "bigint"
    }

    columns {
      name = "temperature_c"
      type = "float"
    }

    columns {
      name = "humidity_pct"
      type = "float"
    }
  }
}