-- Restrict removal to the original shared USDA records. Foreign keys clear
-- links to removed foods while preserving meal snapshots and scan names.
DELETE FROM foods
WHERE owner_profile_id IS NULL AND id IN (
  SELECT id FROM nutrition_sources
  WHERE method = 'direct' AND (
    (source = 'USDA SR Legacy 04/2018 · FDC ' || id AND id IN (
      '168935','169704','168914','172675','174925','168484',
      '170440','169999','173424','173423','171477','175168',
      '175180','172475','171284','171265','170317','173944',
      '171688','169097','171705','167762','167765','169118',
      '169124','169910','169926','174683','168409','170457',
      '169986','170379','170393','170162','170567','172430'
    )) OR
    (source = 'USDA FNDDS 2021–23 · FDC ' || id AND id IN (
      '2707124','2707125','2706437','2706092','2707455','2708959',
      '2708969','2709153','2709160','2708804','2708708','2709456',
      '2709830','2708304','2708325','2707995','2707861','2705702',
      '2705630','2708798','2708730'
    ))
  )
);
DELETE FROM metadata WHERE key = 'seed' AND value = 'usda-1';
