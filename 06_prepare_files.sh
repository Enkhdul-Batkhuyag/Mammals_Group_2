#!/bin/bash
# 06_prepare_files.sh
# Job: for every single-copy orthogroup, build a nucleotide (CDS) file named
#      OGxxxxxxx_GENE.fasta.
# Inputs : Orthofinder single-copy protein files, CDS files (short headers),
#          ${SPECIES}_headers_index.txt files
# Outputs: selection_analysis/
PROJECT=~/btec_640/genome_project/Mammals_Group_2
ORTHO_SC=${PROJECT}/analysis/orthofinder/Single_Copy_Orthologue_Sequences   # protein files (READ ONLY)
SEL=${PROJECT}/analysis/selection_analysis   # working directory for selection analysis
IN=${PROJECT}/analysis/selection_analysis/input_data   # working directory for input data
OUT=${PROJECT}/analysis/selection_analysis/output_data   # working directory for output data
# STEP 1. CREATE DIRECTORIES

mkdir -p "${SEL}" "${IN}" "${OUT}"

# STEP 2. COMBINE ALL CDS FILES INTO ONE FILE (one place to look up any ID)
