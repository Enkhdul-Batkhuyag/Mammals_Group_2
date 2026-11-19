#!/bin/bash
# 06_prepare_files.sh
# Job: for every single-copy orthogroup, build a nucleotide (CDS) file named
#      OGxxxxxxx_GENE.fasta.
# Inputs : Orthofinder single-copy protein files, CDS files (short headers),
#          ${SPECIES}_headers_index.txt files
# Outputs: selection_analysis/
PROJECT=~/btec_640/genomics_project/Mammals_Group_2
ORTHO_SC=${PROJECT}/analysis/orthofinder/OrthoFinder/Results_Nov03/Single_Copy_Orthologue_Sequences   # protein files (READ ONLY)
SEL=${PROJECT}/analysis/selection_analysis   # working directory for selection analysis
IN=${PROJECT}/analysis/selection_analysis/input_data   # working directory for input data
OUT=${PROJECT}/analysis/selection_analysis/output_data   # working directory for output data
FILE=${Homo_sapiens_cds} #CDS file variable
ANALYSIS=${PROJECT}/analysis


# STEP 1. CREATE DIRECTORIES

mkdir -p "${SEL}" "${IN}" "${OUT}"

#Combine your cds files make sure that you are using the ones with the short headers and longest

cat ${ANALYSIS}/*_new_ids_cds.fna > ${IN}/all_species_cds.fna

#Example
#seqkit -n -i ${ORTHO_SC}/OG0001.fa > OG001_headers.txt

#Loop to get the list of sequences per OG
# -n prints the headers names
# -i keeps id before first space
for FILE in ${ORTHO_SC}/OG*; do
#Get orthogroup name from the file name using basename
OG=$(basename ${FILE} | sed 's/.fa//g')
HUMAN_ID=$(seqkit seq -n -i ${FILE} | grep 'homSap')
    seqkit seq -n -i "${FILE}" > "${SEL}/${OG}_headers.txt"
    seqkit grep -f ${SEL}/${OG}_headers.txt ${IN}/all_species_cds.fna > ${IN}/${OG}_nucleotide.fna
GENE=$(grep -w "${HUMAN_ID}" ${ANALYSIS}/homSap_headers_index.txt | grep -o 'gene=[^]]*' | sed 's/gene=//g')
mv ${IN}/${OG}_nucleotide.fna ${IN}/${OG}_${GENE}.fasta
done     
    
#New loop to rename the OG_nucleotide files, how to get genID to match
#assign the file name (OG+geneID.fasta)
#need to get second column in species.txt added to the nucleotide.fna
#for FILE in ${IN}/OG*_nucleotide.fna; do
    # OG name from the file name
    #OG=$(basename ${FILE}_nucleotide.fna)
   #NAME=$(awk 
    #mv "${FILE}" "${OG}_renamed.fasta"
#done








