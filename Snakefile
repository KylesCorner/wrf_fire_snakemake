import csv

def load_fire_ids(csv_path):
    fire_ids = []
    with open(csv_path, newline='') as f:
        reader = csv.DictReader(f)
        for row in reader:
            fire_ids.append(row['fire_id'])
    return fire_ids


localrules:
    generate_namelist,
    prepare_ideal_dir,
    ideal,




FIRE_IDS = load_fire_ids(config["fires_csv"])

# Apply limit if provided
max_fires = config.get("max_fires")
if max_fires is not None:
    FIRE_IDS = FIRE_IDS[:int(max_fires)]



include: "workflow/rules/resources.slurm.smk"
include: "workflow/rules/prepare_namelist.smk"
include: "workflow/rules/wrf.smk"

rule all:
    input:
        # for namelist generation
        expand(
            "{scratch}/{fire}/WRF/namelist.input",
            fire=FIRE_IDS,
            scratch=config["scratch_dir"],
        ),

        # For ideal
        expand(
            "{scratch}/{fire}/WRF/wrfinput_d01",
            fire=FIRE_IDS,
            scratch=config["scratch_dir"],
        ),

        # For WRF
        expand(
            "{scratch}/{fire}/WRF/WRF_READY",
            fire=FIRE_IDS,
            scratch=config["scratch_dir"],
        ),


