CREATE OR REPLACE PROCEDURE check_goal(
    IN p_goal_id INT,
    OUT goal_status TEXT
)
LANGUAGE plpgsql
AS '
DECLARE
    target NUMERIC;
    current NUMERIC;
BEGIN
    SELECT target_amount, current_amount
    INTO target, current
    FROM Goals
    WHERE goal_id = p_goal_id;

    IF target IS NULL THEN
        goal_status := ''Цель не найдена'';
    ELSIF current >= target THEN
        goal_status := ''Цель достигнута'';
    ELSE
        goal_status := ''Цель не достигнута'';
    END IF;
END;
';
