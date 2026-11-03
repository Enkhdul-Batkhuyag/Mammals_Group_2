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
# Version 1.0 Nov 2026
#--------------------------------------------------#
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

# Step 3 from Day 2 Markdown from Dr. Moreno 
# Read comments above to understand, below is a loop to do above commented lines in a loop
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

# Step 4 from Day 2 MD from Dr. Moreno
# Script to combine all .json into one file and make it readable table file using "dataformat"
cat input_data/*/ncbi_dataset/data/assembly_data_report.jsonl > output_data/all_assembly_reports.jsonl     # saving into output directory as one combined file 
# Takes the metadata from all 15 genomes, pull out the accession, species, assembly name and number of protein-coding genes for each, and save them as one table
dataformat tsv genome --inputfile output_data/all_assembly_reports.jsonl --fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding > output_data/genomes_summary.tsv

# Step 5 from Day 2 MD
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

# Step 2a on Day 3 Markdown file from Dr. Moreno
# Script to clean up files and labelings
# Removes psuedogenes and partial CDS, keeps longest isoform and renames sequence headers
# Translates filtered CDS nucleotide seqs to protein sequences
# Test specifically for Homo Sapiens files
#NAME="Homo_sapiens"
#CODE="homSap"

# "seqkit grep" searches sequences by ID, name or seq
# "-n" matches against the full header not just the ID. 
# "-r" treats the as a regular expression allowing partial matches
# "-p" indicates the pattern to search for
# "-v" inverts the match, keeping everything that does NOT match 
#seqkit grep -n -r -p "protein_id=" input_data/${NAME}_cds.fna \
#| seqkit grep -n -r -v -p "pseudo=true" -p "partial=" > analysis/${CODE}_complete.fna
# First grep keeps records that have a protein ID
# Second grep removes psuedogenes and partials, the "|" pipes the outputs of the first grep into the second grep
# Needed two greps since the second grep line has the "-v" flag which will discard the nonmatches

# Header of partial CDS
#seqkit grep -n -r -p "partial=" input_data/Homo_sapiens_cds.fna | seqkit seq -n | head -n 3
# Headers of psuedogenes
#seqkit grep -n -r -p "pseudo=true" input_data/Homo_sapiens_cds.fna | seqkit seq -n | head -n 3
# Headers with no protein IDs
#seqkit grep -n -r -v -p "proteins_id=" input_data/Homo_sapiens_cds.fna | seqkit seq -n | head -n 3
# Script to count how many you removed from previous lines
#seqkit stats input_data/Homo_sapiens_cds.fna analysis/homSap_complete.fna # Then subtract the two values to get what was removed (i.e. partials, pseudogenes and no protein IDs)
# Test to see if above scripts worked
#grep -c "pseudo=true" analysis/homSap_complete.fna
#grep -c "partial=" analysis/homSap_complete.fna

# Loop to do above for all species within species.txt
while read -r NAME CODE; do
    seqkit grep -n -r -p "protein_id=" input_data/${NAME}_cds.fna \
        | seqkit grep -n -r -v -p "pseudo=true" -p "partial=" > analysis/${CODE}_complete.fna
done < input_data/species.txt

seqkit stats analysis/*_complete.fna

# Step 2b 
# Script to longest CDS per gene
# Uses output from last loop to keep the longest IDs per gene

while read -r NAME CODE; do
    seqkit fx2tab -n -l analysis/${CODE}_complete.fna \
    | awk -F'\t' '{ match($1, /\[gene=[^]]+\]/); gene = substr($1, RSTART+6, RLENGTH-7); split($1, id, " "); print gene "\t" id[1] "\t" $2 }' \
    | sort -t$'\t' -k1,1 -k3,3nr \
    | awk -F'\t' '!seen[$1]++ {print $2}' > analysis/${CODE}_longest_ids.txt

    seqkit grep -f analysis/${CODE}_longest_ids.txt analysis/${CODE}_complete.fna > analysis/${CODE}_longest.fna


    # seqkit stats analysis/*_longest.fna (sanity check to see if the number of sequences is less than the previous step)


    # Step 2c from Day 3 MD
    # Script to rename each species sequences and save the original names so we can later retrace if needed
    # Renames each gene with its associated species (i.e. homSap_001 etc)

    # Script to save original headers in a seperate file
    seqkit fx2tab -n analysis/${CODE}_longest.fna > analysis/${CODE}_original_headers.tmp

    # Script to rename headers using "seqkit replace"
    # -p '.+' flag is define the pattern within the replace tool, (.+ makes it so the whole header is match)
    # -r replaces while the {nr} is a seqkit placeholder (i.e. where we add the gene number)
    # --nr-width 5 allows the number in place of the {nr} to be up to 5 digits (00001 vs 1)
    seqkit replace -p '.+' -r ${CODE}_{nr} --nr-width 5 \
        analysis/${CODE}_longest.fna > analysis/${CODE}_new_ids_cds.fna

    # Script to pull the new headers out
    seqkit seq -n analysis/${CODE}_new_ids_cds.fna > analysis/${CODE}_new_ids.tmp

    # Script to join above into an index table
    paste analysis/${CODE}_new_ids.tmp analysis/${CODE}_original_headers.tmp > analysis/${CODE}_headers_index.txt

    # Clean up the .tmp (temporary) files
    rm analysis/${CODE}_new_ids.tmp analysis/${CODE}_original_headers.tmp

    # Script to translate the renamed CDS sequences into protein sequences
    seqkit translate analysis/${CODE}_new_ids_cds.fna > analysis/orthofinder/${CODE}_new_ids_protein.faa
done < input_data/species.txt

seqkit stats analysis/*_longest.fna
seqkit stats analysis/orthofinder/*.faa

# Script to remove any empty files that may have been created during the process
#rm -f analysis/_* analysis/orthofinder/_*

