#!/bin/bash

# Correct paths to compiled binaries
WRFDIR="/anvil/projects/x-cis250773/kyle_krstulich/WRF"
WPSDIR="/anvil/projects/x-cis250773/kyle_krstulich/WPS"

# Load required modules on Anvil
module purge
module load gcc
module load openmpi
module load netcdf-c
module load netcdf-fortran
module load hdf5
#module load jasper


# Set NETCDF paths (correctly)
export NETCDF=$(dirname $(nf-config --includedir))
export PATH=$NETCDF/bin:$PATH
export LD_LIBRARY_PATH=$NETCDF/lib:$LD_LIBRARY_PATH

# Set Jasper paths (if you built it manually)
export JASPERINC="$HOME/opt/jasper/include"
export JASPERLIB="$HOME/opt/jasper/lib"
export PATH="$HOME/opt/jasper/bin:$PATH"
export LD_LIBRARY_PATH="$JASPERLIB:$LD_LIBRARY_PATH"

