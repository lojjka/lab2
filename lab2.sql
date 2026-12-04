
SET client_encoding = 'UTF8';

DROP TABLE IF EXISTS schedule_106;

SELECT lab_number,
       lab_name,
       activity,
       lab_head,
       workplaces_count,
       has_project_equipment,
       department_number
FROM laboratories
WHERE FLOOR(lab_number / 100.0) = 1
  AND has_project_equipment = TRUE
  AND workplaces_count > 20
ORDER BY lab_number;


SELECT day_of_week,
       pair_number
FROM schedule
WHERE lab_number = 106
ORDER BY
    CASE day_of_week
        WHEN 'Понедельник' THEN 1
        WHEN 'Вторник'     THEN 2
        WHEN 'Среда'       THEN 3
        WHEN 'Четверг'     THEN 4
        WHEN 'Пятница'     THEN 5
        WHEN 'Суббота'     THEN 6
        WHEN 'Воскресенье' THEN 7
    END,
    pair_number;

SELECT schedule_id,
       group_number,
       lab_number,
       discipline,
       day_of_week,
       pair_number
INTO schedule_106
FROM schedule
WHERE lab_number = 106;


ALTER TABLE schedule_106
    ADD CONSTRAINT schedule_106_pk PRIMARY KEY (schedule_id);

SELECT * FROM schedule_106
ORDER BY schedule_id;

INSERT INTO schedule_106
    (schedule_id, group_number, lab_number, discipline, day_of_week, pair_number)
SELECT s.schedule_id,
       s.group_number,
       s.lab_number,
       s.discipline,
       s.day_of_week,
       s.pair_number
FROM schedule AS s
WHERE FLOOR(s.lab_number / 100.0) = 1
  AND NOT EXISTS (
      SELECT 1
      FROM schedule_106 AS t
      WHERE t.schedule_id = s.schedule_id
  );

SELECT * FROM schedule_106
ORDER BY lab_number, day_of_week, pair_number;


UPDATE schedule_106
SET lab_number = CASE lab_number
                     WHEN 104 THEN 106
                     WHEN 106 THEN 104
                 END
WHERE pair_number = 5
  AND lab_number IN (104, 106);

SELECT schedule_id, group_number, lab_number, discipline, day_of_week, pair_number
FROM schedule_106
WHERE pair_number = 5
ORDER BY schedule_id;


DELETE FROM schedule_106
WHERE day_of_week = 'Вторник';

SELECT * FROM schedule_106
ORDER BY schedule_id;

SELECT department_number,
       has_project_equipment,
       COUNT(*) AS labs_count
FROM laboratories
GROUP BY department_number, has_project_equipment
ORDER BY department_number, has_project_equipment;

SELECT department_number,
       COUNT(*) FILTER (WHERE has_project_equipment)     AS with_equipment,
       COUNT(*) FILTER (WHERE NOT has_project_equipment) AS without_equipment,
       COUNT(*)                                           AS total_labs
FROM laboratories
GROUP BY department_number
ORDER BY department_number;

SELECT department_number,
       COUNT(*)                            AS labs_count,
       SUM(workplaces_count)               AS total_workplaces,
       ROUND(AVG(workplaces_count), 2)     AS avg_workplaces,
       MIN(workplaces_count)               AS min_workplaces,
       MAX(workplaces_count)               AS max_workplaces
FROM laboratories
GROUP BY department_number
ORDER BY department_number;
