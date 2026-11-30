CREATE OR REPLACE FUNCTION indicia.f_combine_scratchpad_lists(
	title character varying,
	user_id integer,
	list_ids integer[],
	OUT success boolean)
    RETURNS boolean
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$
DECLARE new_list_id integer;
BEGIN

IF (SELECT COUNT(DISTINCT entity) FROM scratchpad_lists WHERE id = ANY(list_ids)) > 1 THEN
  RAISE EXCEPTION 'Cannot combine lists of different types';
END IF;

IF (SELECT COUNT(DISTINCT website_id) FROM scratchpad_lists WHERE id = ANY(list_ids)) > 1 THEN
  RAISE EXCEPTION 'Cannot combine lists of different websites';
END IF;

INSERT INTO scratchpad_lists (
  title,
  description,
  entity,
  created_on,
  created_by_id,
  updated_on,
  updated_by_id,
  website_id
)
VALUES (
  title,
  'List created by combining the following: ' || (SELECT string_agg(l.title, '; ') FROM scratchpad_lists l WHERE id = ANY(list_ids)) || '.',
  (SELECT DISTINCT entity FROM scratchpad_lists WHERE id = ANY(list_ids)),
  now(),
  user_id,
  now(),
  user_id,
  (SELECT DISTINCT website_id FROM scratchpad_lists WHERE id = ANY(list_ids))
)
RETURNING id INTO new_list_id;

INSERT INTO scratchpad_list_entries(scratchpad_list_id, entry_id, created_on, created_by_id, updated_on, updated_by_id)
SELECT DISTINCT new_list_id, entry_id, now(), user_id, now(), user_id
FROM scratchpad_list_entries
WHERE scratchpad_list_id = ANY(list_ids)
AND deleted=false;

END;
$BODY$;
