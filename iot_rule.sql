SELECT
  device_id,
  timestamp AS ts,
  temperature_c,
  humidity_pct
FROM 'sensors/+/telemetry'