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
FILE=${Homo_sapiens_cds} #CDS file variable
# STEP 1. CREATE DIRECTORIES

mkdir -p "${SEL}" "${IN}" "${OUT}"

# STEP 2. COMBINE ALL CDS FILES INTO ONE FILE (one place to look up any ID)
for FILE in *.fasta; do
    seqkit seq "$FILE" >> /input_data/combined.fasta
done


#Combine your cds files make sure tht you are using the ones with hte short headers and longest

cat *_new_ids_cds.fna > all_species_cds.fna

#Get the list of sequences per OG
seqkit seq -n ORTHO_SC/OG0001.fa > OG001_headers.txt

#Loop
# -n prints the headers names
# -i keeps id before first space
for file in ORTHO_SC/*.fa; do
    seqkit seq -n -i "$

# Script from MD2/Dula's script LINES 32-38
## Script to add headers for each column
seqkit stats -T input_data/Homo_sapiens_protein.faa | head -n 1 > output_data/protein_statistics.txt
# Loop to calculate the statistics with "seqkit" and "stats"
# Loop through each species' protein file, calculate its statistics with seqkit stats, remove the repeated header (tail -n +2), and add the row to the same file (>>)
for FILE in input_data/*_protein.faa; do
    seqkit stats -T "${FILE}" | tail -n +2 >> output_data/protein_statistics.txt
done


seqtkit grep 0G001_headers.txt all_species_cds.fna > OG001_nucleotides.fna

## RENAME



