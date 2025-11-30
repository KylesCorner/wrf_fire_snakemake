###############################################################################
# Snakemake reusable SLURM resource presets
# These map directly into sbatch parameters via the Snakemake SLURM executor.
###############################################################################

# For serial jobs (ideal.exe, metgrid, ungrib)
SLURM_SERIAL = {
    "slurm_time": 10,
    "slurm_mem": 2000,   # ideal.exe needs netcdf + alloc_space
    "threads": 1,
    "runtime": 10,
}

# For small OpenMP tasks (light geogrid or preprocessing)
SLURM_SMALL = {
    "slurm_time": 20,
    "slurm_mem": 8000,
    "threads": 4,        # 4 OMP threads
    "runtime": 5,
}

# For heavier OpenMP tasks (geogrid.exe)
SLURM_MEDIUM = {
    "slurm_time": 700,
    "slurm_mem": 128000,
    "threads": 64,        # 8 OMP threads for geogrid
    "runtime": 360,
}

# For MPI parallel jobs (wrf.exe)
# NOTE: threads=N = number of MPI ranks (ntasks)
SLURM_LARGE = {
    "slurm_time": 700,
    "slurm_mem": 256000,
    "threads":128,
    "runtime": 360,
}
