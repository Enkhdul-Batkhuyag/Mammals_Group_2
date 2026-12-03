### Alignment and Selection analysis
### Author: Jason Looney
### Mammals Group 2
## Version 1
###
## Instructions:
## Modify this script with the corresponding variables


### Variables
PAL2NAL=~/btec_640/genomics_project/Mammals_Group_2/PAL2NAL.pl #(step 3a - genome_project_05.md)
ORTHODIR=~/btec_640/genomics_project/Mammals_Group_2/analysis/orthofinder/OrthoFinder/Results_Nov03/Single_Copy_Orthologue_Sequences 
CDS_DIR=~/btec_640/genomics_project/Mammals_Group_2/analysis/selection_analysis/input_data
SELECTION_DIR=~/btec_640/genomics_project/Mammals_Group_2/analysis/selection_analysis/Alignment_data

## Make new directory
mkdir -p ${SELECTION_DIR}
## Create a log file with all the Orthogroups names to assign a PREFIX

<<<<<<< HEAD:07_alignment.sh
ls ${CDS_DIR} | sed 's/\.fasta$//' > ${SELECTION_DIR}/OG_prefix.txt
=======
ls ${CDS_DIR} | sed 's/\.fasta//' > ${SELECTION_DIR}/OG_prefix.txt
>>>>>>> 58a0251be3df19b16c6d70316bda3d7884dc5ac3:scripts/07_alignment.sh

# Remove stop codons and make alignments


 #Remove the * (stop codon) at the end of the PROTEIN sequence file
#cat OG_prefix.fa | while read NAME; do
#seqkit replace -s -p '\*$' -r '' ${NAME}_protein.fna > $SELECTION_DIR/${NAME}_nostop.fna

# CDS: remove the last 3 nucleotides if they correspond to a stop codon at the end  of each sequence
#seqkit replace -s -p '(?i)(TAA|TAG|TGA)$' -r '' ${YOUR_NUCLEOTIDE_FILE_FROM_STEP_2a} > ${NUCLEOTIDE_WITHOUT_STOP_CODON_OUTPUT}.fasta


while read -r PREFIX
do
    # 1. Remove the stop codon at the end of the PROTEIN sequences
    seqkit replace -s -p '\*$' -r '' ${ORTHODIR}/${PREFIX}.fa \
        | seqkit sort -n > ${SELECTION_DIR}/${PREFIX}_protein_final.faa

    # 2. Remove the stop codon at the end of the CDS sequences
    seqkit replace -s -p '(?i)(TAA|TAG|TGA)$' -r '' ${CDS_DIR}/${PREFIX}_*.fasta \
        | seqkit sort -n > ${SELECTION_DIR}/${PREFIX}_cds_final.fasta

    # 3. Protein alignment
    mafft --auto --quiet ${SELECTION_DIR}/${PREFIX}_protein_final.faa > ${SELECTION_DIR}/${PREFIX}_protein.aln

    # 4. Codon alignment
     ${PAL2NAL} ${SELECTION_DIR}/${PREFIX}_protein.aln ${SELECTION_DIR}/${PREFIX}_cds_final.fasta -output fasta > ${SELECTION_DIR}/${PREFIX}_codon_aln.fasta

    # 5. Remove the numbers from the headers: homSap_125 -> homSap
    seqkit replace -p '_[0-9]+$' -r '' ${SELECTION_DIR}/${PREFIX}_codon_aln.fasta > ${SELECTION_DIR}/${PREFIX}_final_aln.fasta

done < ${SELECTION_DIR}/OG_prefix.txt
