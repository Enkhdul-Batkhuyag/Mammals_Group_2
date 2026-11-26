#!/bin/bash
#---------------------------------------------------#
# Selection Analysis Script
# Authors:
#   - Enkhdul Batkhuyag
#   - Ciara Briones
#   - Nomthandanzo Nsingo
#   - Jason Looney
#   - Amber Wright
# Version 1.0 23 Nov 2026
#---------------------------------------------------#

#Define variables
WORKDIR=/btec_640/genomics_project/Mammals_Group_2
ALIGNDIR= ${WORKDIR}/analysis/selection_analysis/input_data 
TREE_FILE= ${WORKDIR}/analysis/mammals_tree.nwk #where the species tree is saved
OUTDIR= ${WORKDIR}/analysis/selection_analysis/busted_results #where JSON file will be saved


mkdir -p ${OUTDIR}

#loop through every alignment files
for FILE in ${ALIGNDIR}/*_final_aln.fasta; do
   PREFIX=$(basename ${FILE} | sed 's/_final_aln.fasta//g') #extract the prefix from the file name


#run hyphy busted for each alignment file
hyphy CPU=2 busted \
   --alignment ${ALIGNDIR}/${FILE} \
   --tree ${TREE_FILE} \
   --branches Foreground \
   --output ${OUTDIR}/${PREFIX}_busted.json

   done     