localrules: prepare_wps_dir

rule prepare_wps_dir:
    output:
        "{scratch}/{fire}/WPS/READY"
    shell:
        """
        mkdir -p {wildcards.scratch}/{wildcards.fire}/WPS
        touch {output}
        """

rule geogrid:
    input:
        ready="{scratch}/{fire}/WPS/READY",
        wps_template="templates/namelist.wps"
    output:
        "{scratch}/{fire}/WPS/geo_em.d01.nc"
    resources:
        **SLURM_MEDIUM
    threads: 16   # <-- REQUIRED so Snakemake knows it's a cluster job
    shell:
        r"""
        # Load modules
        source {config[env_script]}

        # Setup run dir
        RUNDIR="{wildcards.scratch}/{wildcards.fire}/WPS"
        mkdir -p "$RUNDIR"

        # Link geogrid.exe
        ln -sf {config[wps_geogrid_exe]} "$RUNDIR/geogrid.exe"

        # Copy namelist wps
        cp {input.wps_template} "$RUNDIR/namelist.wps"

        cd "$RUNDIR"

        ./geogrid.exe > geogrid.log 2>&1
        """


