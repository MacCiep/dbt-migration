{% snapshot appointments_snapshot %}
    {{
        config(
          target_schema='snapshots',
          unique_key='id',
          strategy='check',
          check_cols=['patient_id', 'doctor_id', 'appointment_date', 'reason'],
          invalidate_hard_deletes=true
        )
    }}
    
    -- Snapshot to track appointment changes over time
    -- Captures: patient reassignments, doctor changes, rescheduling, reason updates
    -- Business value: Appointment lifecycle analysis, operational efficiency metrics
    
    SELECT 
        id,
        patient_id,
        doctor_id, 
        appointment_date,
        reason,
        CURRENT_TIMESTAMP as snapshot_timestamp
    FROM {{ source('healthcare', 'appointments') }}
    
{% endsnapshot %}
