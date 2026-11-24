#!/bin/bash
# Day4script.sh

# Define working directory
WORKDIR=~/btec_640/genomics_project/Mammals_Group_2

# Define input and analysis directories
INPUT_DIR="${WORKDIR}/input_data"
ANALYSIS_DIR="${WORKDIR}/analysis"
# Define directories
ORTHO_DIR="$WORKDIR/analysis/orthofinder/OrthoFinder/Results_Nov03/Orthogroups/Copy"
OUTPUT_DIR="$WORKDIR/analysis/orthogroups"


PROT_SUFFIX="_new_ids_protein" 

sed -i 's/_new_ids_protein//g' ${ORTHO_DIR}/Puppy_Orthogroups.GeneCount.tsv

mkdir -p "$OUTPUT_DIR"
 
SP1="homSap"
SP2="musMus"
SP3="bosTau"

#Lost genes

awk -F'\t' -v s1="${SP1}" -v s2="${SP2}" -v s3="${SP3}" '
    NR==1 {for (COLUMN=2; COLUMN<NF; COLUMN++) {if ($COLUMN==s1) c1=COLUMN; if ($COLUMN==s2) c2=COLUMN; if ($COLUMN==s3) c3=COLUMN}
           print; next}
    {LOST=0; for (COLUMN=2; COLUMN<NF; COLUMN++) if ($COLUMN==0) LOST++}
    LOST==3 && $c1==0 && $c2==0 && $c3==0' \
    ${ORTHO_DIR}/Puppy_Orthogroups.GeneCount.tsv > ${OUTPUT_DIR}/putative_OG_lost_in_mammals.tsv



##### OG0000 this means nothing
##### OG0000 | GeneID USING HOMSAP AS YOUR REFERENCE 



### You have homSap headers and GENE_IDS in homSap_headers_index 

### Give me a workflow, if I give you a two columns table with OGNUMBER AND GENEID, in a loop, how would you add a extra column to your putative_gene_losses table.