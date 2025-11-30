rule generate_namelist:
    input:
        template = config["wrf_namelist_template"],
        csv      = config["fires_csv"],
    output:
        "{scratch}/{fire}/WRF/namelist.input"
    params:
        script = config["prepare_namelist_script"],
        fire_id="{fire}"
    shell:"""
        mkdir -p {wildcards.scratch}/{wildcards.fire}/WRF
        python3 {params.script} {params.fire_id} {input.csv} {input.template} {output}
        """

