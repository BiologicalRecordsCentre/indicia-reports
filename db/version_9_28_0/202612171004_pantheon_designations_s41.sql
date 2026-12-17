CREATE INDEX ix_pantheon_designation_mappings_abbr ON pantheon.designation_mappings(abbreviation);

ALTER TABLE pantheon.designation_mappings
ADD COLUMN override character varying;

COMMENT ON COLUMN pantheon.designation_mappings.override IS 'Replace the original designation with this if it is set. This affects the designations column, not the current_designations column.';

UPDATE pantheon.designation_mappings
SET output_label='Priority Species - research only',
  override='Priority Species - research only'
WHERE output_label='S41. Priority Species - research only';

UPDATE pantheon.designation_mappings
SET output_label='Priority Species',
  override='Priority Species'
WHERE output_label='S41. Priority Species';