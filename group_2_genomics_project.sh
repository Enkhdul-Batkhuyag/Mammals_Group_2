#### GENOMICS PROJECT
#---------------------------------------------------#
#### !/bin/bash
#---------------------------------------------------#
#group_2_genomics_project.sh
#---------------------------------------------------#
# Authors:
#   - Enkhdul Batkhuyag
#   - Ciara Briones 
#   - Nomthandanzo 
#   - Jason Looney
#   - Amber Wright
# Version 1.0 Nov 2023
WORKDIR="Mammals_Group_2"
INPUTDIR="input_data"
OUTDIR="output_data"
ANALYSISDIR="analysis"
SRCDIR="src"
# Go to Mammals_Group_2 working directory
#cd $WORKDIR
# Make input_data, output_data, and analysis directories. Include README.d file
#mkdir -p input_data analysis output_data
#echo "# Input Data: Raw data that you download. **Never** modify it. Everything from NCBI goes here." > input_data/README.md
#echo "# Analysis: Intermediate files: the work in progress." > analysis/README.md
#echo "# Output Data: Final results: tables, files you will report." > output_data/README.md
# Remove input_data from gitignore file
#nano .gitignore
# Script to download CDS and proteins
#datasets download genome taxon "Homo sapiens" --reference --assembly-source RefSeq --include cds,protein --filename input_data/Homo_sapiens.zip

#unzip input_data/Homo_sapiens.zip -d input_data/Homo_sapiens
#ls -R input_data/Homo_sapiens

# Loop do to above 
while read -r SPECIES || [[ -n "$SPECIES" ]]       # extra line after "||" makes sure we dont skip any species, "read" command will only run if there is a newline but if the "species.txt" file has no newline the loop will fail, so added a || gate to catch all species 
    do 
    SP=$(echo "$SPECIES" | sed 's/ /_/g')                          # Replaces spaces in within the file with underscores
    datasets download genome taxon "${SPECIES}" --reference --assembly-source RefSeq --include cds,protein --filename input_data/"${SP}".zip
    unzip -o input_data/"${SP}".zip -d input_data/"${SP}"       # Loop to pull the relevent files from NCBI
    echo "Downloading ${SPECIES}..."                            # Short message to update progress on loop
    cp input_data/"${SP}"/ncbi_dataset/data/*/cds_from_genomic.fna input_data/"${SP}"_cds.fna    # "cp" command copies the CDS and protein files and gives them species-specific name in input_data
    cp input_data/"${SP}"/ncbi_dataset/data/*/protein.faa input_data/"${SP}"_protein.faa         # input_data/"${SP}"/ncbi_dataset/data/ is the folder we created with the unzip command with * to catch all. # "input_data/"${SP}"_cds.fna/protein.faa" adds the species name to each NCBI file 
done < input_data/species.txt

# Script to combine all .json into one file and make it readable table file using "dataformat"
cat input_data/*/ncbi_dataset/data/assembly_data_report.jsonl > output_data/all_assembly_reports.jsonl     # saving into output directory as one combined file 
# Takes the metadata from all 15 genomes, pull out the accession, species, assembly name and number of protein-coding genes for each, and save them as one table
dataformat tsv genome --inputfile output_data/all_assembly_reports.jsonl --fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding > output_data/genomes_summary.tsv

# Script to add headers for each column
seqkit stats -T input_data/Homo_sapiens_protein.faa | head -n 1 > output_data/protein_statistics.txt
# Loop to calculate the statistics with "seqkit" and "stats"
# Loop through each species' protein file, calculate its statistics with seqkit stats, remove the repeated header (tail -n +2), and add the row to the same file (>>)
for FILE in input_data/*_protein.faa; do
    seqkit stats -T "${FILE}" | tail -n +2 >> output_data/protein_statistics.txt
done

# Same loop but for genomic data
seqkit stats -T input_data/Homo_sapiens_cds.fna | head -n 1 > output_data/cds_statistics.txt
for FILE in input_data/*_cds.fna; do
    seqkit stats -T "${FILE}" | tail -n +2 >> output_data/cds_statistics.txt
done


