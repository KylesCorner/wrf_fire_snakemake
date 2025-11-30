###############################################
# Prepare ideal directory
###############################################
rule prepare_ideal_dir:
    input:
        namelist = "{scratch}/{fire}/WRF/namelist.input",
        sounding_template = "templates/input_sounding",
    output:
        ready   = "{scratch}/{fire}/WRF/READY_IDEAL",
        sounding = "{scratch}/{fire}/WRF/input_sounding"
    shell:
        r"""
        RDIR="{wildcards.scratch}/{wildcards.fire}/WRF"
        mkdir -p "$RDIR"

        cp {input.sounding_template} "$RDIR/input_sounding"

        touch {output.ready}
        """

###############################################
# Run ideal.exe
###############################################
rule ideal:
    input:
        wrf_namelist = "{scratch}/{fire}/WRF/namelist.input",
        ready = "{scratch}/{fire}/WRF/READY_IDEAL",
        sounding = "{scratch}/{fire}/WRF/input_sounding"
    output:
        "{scratch}/{fire}/WRF/wrfinput_d01"
    params:
        envscript = config["env_script"],    # Your netcdf/module load script
        wrf_dir   = config["wrf_dir"]        # e.g. /anvil/.../WRF
    shell:
        """
        # Load WRF build environment
        source {params.envscript}

        RUNDIR="{wildcards.scratch}/{wildcards.fire}/WRF"
        cd "$RUNDIR"

        # Link or copy ideal.exe
        ln -sf {params.wrf_dir}/ideal.exe ideal.exe

        ./ideal.exe > ideal.log 2>&1

        """ 

###############################################
# Run wrf.exe (MPI)
###############################################
rule wrf:
    benchmark:
            "{scratch}/{fire}/WRF/benchmarks/wrf_benchmark.txt"
    input:
        # WRF must run after ideal.exe
        wrfinput = "{scratch}/{fire}/WRF/wrfinput_d01"
    output:
        # Example: require the first wrfout file
        ready = "{scratch}/{fire}/WRF/WRF_READY",
    params:
        envscript = config["env_script"],
        wrf_dir   = config["wrf_dir"]
    resources:
        **SLURM_LARGE
    shell:
        r"""
         # Snakemake wraps this with 'set -euo pipefail' by default.
        # We temporarily relax -e so we can inspect srun's exit code.
        set +e

        # Load dependencies (MPI, netCDF)
        source {params.envscript}

        export OMP_NUM_THREADS=1

        # Run directory
        RUNDIR="{wildcards.scratch}/{wildcards.fire}/WRF"
        cd "$RUNDIR"

        # Link wrf.exe into the run directory
        ln -sf {params.wrf_dir}/wrf.exe wrf.exe

        echo "Running WRF with {resources.threads} MPI ranks via srun"
        /usr/bin/time -v srun -A cis250773 -p wholenode --nodes=1 --ntasks={resources.threads} \
             --cpus-per-task=1 --exclusive --mpi=pmi2 ./wrf.exe > wrf.log 2>&1
        rc=$?

        # Restore 'exit on error' for anything after this logic
        #set -e

        if [ "$rc" -ne 0 ]; then
            if grep -q "SUCCESS COMPLETE WRF." rsl.error.0000; then
                echo "[wrf] WRF-Fire stopped at domain boundary; treating as SUCCESS for this workflow."
            else
                echo "[wrf] WRF exited with non-zero code $rc. See wrf.log for details." >&2
                exit "$rc"
            fi
        fi

        # If we get here, we consider the run good enough for this pipeline
        touch WRF_READY
        """

