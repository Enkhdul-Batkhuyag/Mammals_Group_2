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
cd WORKDIR
# Make input_data, output_data, and analysis directories. Include README.d file
mkdir -p input_data analysis output_data
echo "# Input Data: Raw data that you download. **Never** modify it. Everything from NCBI goes here." > input_data/README.md
echo "# Analysis: Intermediate files: the work in progress." > analysis/README.md
echo "# Output Data: Final results: tables, files you will report." > output_data/README.md
# Remove input_data from gitignore file
nano .gitignore
# Script to download CDS and proteins
#datasets download genome taxon "Homo sapiens" --reference --assembly-source RefSeq --include cds,protein --filename input_data/Homo_sapiens.zip

#unzip input_data/Homo_sapiens.zip -d input_data/Homo_sapiens
#ls -R input_data/Homo_sapiens

# Loop do to above 
while read -r Species || [[ -n "$Species" ]]
    do 
    SP="${Species// /_}"
    datasets download genome taxon "${Species}" --reference --assembly-source RefSeq --include cds,protein --filename input_data/"${SP}".zip
    unzip -o input_data/"${SP}".zip -d input_data/"${SP}"
    echo "Downloading ${Species}..." 
    cp input_data/"${SP}"/ncbi_dataset/data/*/cds_from_genomic.fna input_data/"${SP}"_cds.fna    # "cp" command copies 
    cp input_data/"${SP}"/ncbi_dataset/data/*/protein.faa input_data/"${SP}"_protein.faa
done < input_data/species.txt
cat input_data/*/ncbi_dataset/data/assembly_data_report.jsonl > output_data/all_assembly_reports.jsonl
dataformat tsv genome --inputfile output_data/all_assembly_reports.jsonl --fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding > output_data/genomes_summary.tsv