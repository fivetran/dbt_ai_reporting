{{ config(enabled=ai_reporting_claude_code_enabled() or ai_reporting_openai_code_enabled()) }}

-- One row per platform, source_relation, date_day, and user. estimated_cost is USD on claude
-- rows always; on openai rows it's populated only when the openai__credit_rate var (or the earlier
-- openai__code_report_credit_rate) is set, converting Codex credits to an estimated USD figure; otherwise null.
-- credits is OpenAI's own credit unit with no published USD conversion -- always null on claude rows, and null
-- on openai rows when the source reports no credits (the Codex Analytics API stopped returning them on 2026-10-10).

with code_report as (

    select *
    from {{ ref('int_ai_reporting__code_report') }}
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['platform', 'source_relation', 'date_day', 'user_id', 'user_email']) }} as code_report_id,
        platform,
        source_relation,
        date_day,
        user_id,
        user_email,
        count_lines_of_code_added,
        count_lines_of_code_removed,
        count_sessions,
        count_models_used,
        tokens_input,
        tokens_output,
        tokens_cache_read,
        tokens_cache_creation,
        total_tokens,
        estimated_cost,
        estimated_cost_currency,
        credits
    from code_report
)

select *
from final
