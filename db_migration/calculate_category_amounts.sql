DROP FUNCTION IF EXISTS calculate_category_amounts(
    integer,
    timestamp,
    timestamp
    );

CREATE OR REPLACE FUNCTION calculate_category_amounts(
    account_id_param INT,
    start_date_param TIMESTAMP,
    end_date_param TIMESTAMP
)
RETURNS TABLE (
    logement DOUBLE PRECISION,
    transfer_amount DOUBLE PRECISION
) AS $$
BEGIN
RETURN QUERY
SELECT
    COALESCE(
            SUM(
                    CASE
                        WHEN tc.name = 'Logement'
                            THEN t.value
                        ELSE 0
                        END
            ), 0
    ) AS logement,

    COALESCE(
            SUM(
                    CASE
                        WHEN tc.name = 'Transfer'
                            THEN t.value
                        ELSE 0
                        END
            ), 0
    ) AS transfer_amount

FROM transaction_category tc

         LEFT JOIN "transaction" t
                   ON tc.id = t.transaction_category_id
                       AND t.date_time_transaction
                          BETWEEN start_date_param AND end_date_param

WHERE t.transaction_id IN (
    SELECT at.transaction_id
    FROM account_transactions at
WHERE at.account_id = account_id_param
    );
END;
$$ LANGUAGE plpgsql;