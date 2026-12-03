# Genome Project: Mammals (Group 2) 



### Activity goals:
- Download genomic data from NCBI with `datasets`, choosing **only** the files you need.
- Use a loop to download data for many species.
- Keep track of which genome you used for each species (All of this information should be written in the markdown document).
- Start exploring and understanding `seqkit` tool, [documentation](https://bioinf.shenwei.me/seqkit/) to manipulate your data. 
- Rename the files and the fasta headers using `seqkit`, get your file statiscs with `seqtkit`


<br>

### Creating Directories
Create the `input_data`, `analysis` and `output_data` directories under `Mammals_Group2` subdirectory in `genomics_project` main directory

### Creating .txt File

Under `input_data` directory, create a file called `species.txt`

Create a table with species Class, Species and Common name (see below)


### Our 15 species

Inside `input_data`, create a file named `species.txt` write down **ONLY** the scientific name per line:
(You can do this either with `nano` or with your VS_code mounted in Tule).



| Class | Species | Common name | Accession Number |
| --- | --- | --- | --- |
| Mammals | *Homo sapiens* | Human | GCF_000001405.40 |
| | *Mus musculus* | Mouse | GCF_000001635.27 |
| | *Bos taurus* | Cow | GCF_002263795.3 |
| Birds | *Gallus gallus* | Chicken | GCF_016699485.2 |
| | *Taeniopygia guttata* | Zebra finch | GCF_048771995.1 |	
| | *Anas platyrhynchos* | Mallard duck | GCF_047663525.1 |
| Reptiles | *Anolis carolinensis* | Green anole lizard | GCF_035594765.1 |
| | *Alligator mississippiensis* | American alligator | GCF_030867095.1 |
| | *Chrysemys picta* | Painted turtle | GCF_011386835.1 |
| Amphibians | *Xenopus tropicalis* | Western clawed frog | GCF_000004195.4 |
| | *Rana temporaria* | Common frog | GCF_905171775.1 |
| | *Bufo bufo* | Common toad | GCF_905171765.1 |
| Fishes | *Danio rerio* | Zebrafish | GCF_052040795.2 |
| | *Oryzias latipes* | Medaka | GCF_053564925.1 |
| | *Takifugu rubripes* | Pufferfish | GCF_901000725.3 |


<br>

To open the file:
```bash
cat species.txt
wc -l species.txt
```

To save changes in the server:
```bash
Git pull (to download the latest changes from GitHub into local project)
Git add "file_name"
Git commit
Git push origin main
```

### Downloading file from the NCBI dataset
Use this loop to:
 - Download multiple files of the species listed on the species.txt file.
 - Unzip the files
 :warning: use `unzip`  instead of `gunzip`! always look at the file extensions to choose if you should use `gunzip` or `unzip`:
`gunzip` is used to decompress .gz (gzip) files, while `unzip` is used to extract .zip archives.
 - copy the genomic (.fna) and protein (.faa) files then save each file with the species name.

```bash
while read -r Species || [[ -n "$Species" ]]
    do 
    SP="${Species// /_}"
    datasets download genome taxon "${Species}" --reference --assembly-source RefSeq --include cds,protein --filename input_data/"${SP}".zip
    unzip -o input_data/"${SP}".zip -d input_data/"${SP}"
    echo "Downloading ${Species}..." 
    cp input_data/"${SP}"/ncbi_dataset/data/*/cds_from_genomic.fna input_data/"${SP}"_cds.fna 
    cp input_data/"${SP}"/ncbi_dataset/data/*/protein.faa input_data/"${SP}"_protein.faa
done < input_data/species.txt
```

1. After downloading and extracting the genome data for each species, the workflow copied the CDS and protein sequence files into the main input_data directory and renamed them using the species name.
2. The variable SP replaced  spaces in the species name with underscores. For example, Homo sapiens became Homo_sapiens. This made it possible to use the species name as a consistent filename prefix
3. The cp command meant copy
4. Adding the species name to each filename prevented files from different species from having identical names. This made the sequence files easier to identify and organize for downstream bioinformatics analyses
5. The process was repeated for every species listed in analysis/species.txt, producing a separate, clearly named CDS file and protein file for each species. 

The command below allows us to test the script before we run it
``` bash
bash -n yourscript.sh
```

<br>

Combining all .json into one file and make it readable table file using "dataformat"
```bash
cat input_data/*/ncbi_dataset/data/assembly_data_report.jsonl > output_data/all_assembly_reports.jsonl
```
This saves one combined file into the `output` directory.

Taking the metadata from all 15 genomes, pull out the accession, species, assembly name and number of protein-coding genes for each, and save them as one table.
```bash
dataformat tsv genome --inputfile output_data/all_assembly_reports.jsonl --fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding > output_data/genomes_summary.tsv
```
Adding headers for each column
```bash
seqkit stats -T input_data/Homo_sapiens_protein.faa | head -n 1 > output_data/protein_statistics.txt
```

### Calculating Sequence Statistics Using SeqKit
We use Seqkit stat command to summarise and make comparison between protein sequences and DNA sequences.

Use this loop to go through each species' protein file, calculate its statistics with seqkit stats, remove the repeated header (tail -n +2), and add the row to the same file:
```bash
for FILE in input_data/*_protein.faa; do
    seqkit stats -T "${FILE}" | tail -n +2 >> output_data/protein_statistics.txt
done
```

Repeat for genomic data:
```bash
seqkit stats -T input_data/Homo_sapiens_cds.fna | head -n 1 > output_data/cds_statistics.txt
for FILE in input_data/*_cds.fna; do
    seqkit stats -T "${FILE}" | tail -n +2 >> output_data/cds_statistics.txt
done
```


## Step-by-Step Tutorial: Generating Genome Statistics with SeqKit

### Combine the genome assembly reports

First, combine the `assembly_data_report.jsonl` files from the genome directories into one file in `output_data`.

```bash
cat input_data/*/ncbi_dataset/data/assembly_data_report.jsonl > output_data/all_assembly_reports.jsonl
```

The `cat` command combines the files, while `>` saves the combined contents into `all_assembly_reports.jsonl`.

### Create a genome summary table

Use `dataformat` to extract the genome accession, organism name, assembly name, and number of protein-coding genes.

```bash
dataformat tsv genome \
    --inputfile output_data/all_assembly_reports.jsonl \
    --fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding \
    > output_data/genomes_summary.tsv
```

This produces a tab-separated table called `genomes_summary.tsv`.

### Understand the `seqkit stats` command

SeqKit is a bioinformatics toolkit used to analyze biological sequence files. The `seqkit stats` command calculates basic statistics for FASTA or FASTQ sequence files, including the number of sequences and their lengths.

**Basic syntax:**

```bash
seqkit stats [OPTIONS] FILE
```

- `seqkit stats` calculates sequence statistics.
- `-T` formats the output as a tab-separated table.
- `FILE` is the input FASTA or FASTQ file.
- The output includes the file name, format, sequence type, number of sequences, total sequence length, minimum length, average length, and maximum length.

For example:

```bash
seqkit stats -T input_data/Homo_sapiens_protein.faa
```

This calculates statistics for the human protein sequence file.

### Generate statistics for all protein files

First, save the column headers from the human protein file into `protein_statistics.txt`.

```bash
seqkit stats -T input_data/Homo_sapiens_protein.faa | head -n 1 > output_data/protein_statistics.txt
```

Next, use a loop to calculate statistics for every protein FASTA file:

```bash
for FILE in input_data/*_protein.faa; do
    seqkit stats -T "${FILE}" | tail -n +2 >> output_data/protein_statistics.txt
done
```

**How the loop works:**

1. `for FILE in input_data/*_protein.faa` finds each file whose name ends in `_protein.faa`.
2. `seqkit stats -T "${FILE}"` calculates statistics for the current file.
3. `tail -n +2` skips the header row so the column headings are not repeated.
4. `>>` appends each file's statistics to `protein_statistics.txt`.

The final file contains one header row followed by the statistics for all the protein files.

### Generate statistics for all CDS files

CDS stands for *coding DNA sequence*. Repeat the same process for the CDS FASTA files.

First, create the header:

```bash
seqkit stats -T input_data/Homo_sapiens_cds.fna | head -n 1 > output_data/cds_statistics.txt
```

Then calculate and append the statistics for every CDS file:

```bash
for FILE in input_data/*_cds.fna; do
    seqkit stats -T "${FILE}" | tail -n +2 >> output_data/cds_statistics.txt
done
```

This creates `cds_statistics.txt`, containing the statistics for all CDS files in one table.

### Check the output files

Use the following commands to inspect the results:

```bash
head output_data/protein_statistics.txt
head output_data/cds_statistics.txt
head output_data/genomes_summary.tsv
```

### Get the statistics for each protein and cds file


Sequence statistics for protein and CDS files

### A. Protein sequence statistics

| Species | Number of sequences | Total length (aa) | Minimum length (aa) | Average length (aa) | Maximum length (aa) |
| --- | --- | --- | --- | --- | --- |
| Alligator mississippiensis | 48,040 | 33,294,347 | 31 | 693.1 | 34,716 |
| Anas platyrhynchos | 53,083 | 41,266,546 | 31 | 777.4 | 35,252 |
| Anolis carolinensis | 47,443 | 34,965,757 | 31 | 737.0 | 33,582 |
| Bos taurus | 64,745 | 44,315,024 | 28 | 684.5 | 35,421 |
| Bufo bufo | 38,109 | 27,172,533 | 31 | 713.0 | 33,929 |
| Chrysemys picta | 85,016 | 61,780,239 | 31 | 726.7 | 37,768 |
| Danio rerio | 94,068 | 72,110,901 | 25 | 766.6 | 31,787 |
| Gallus gallus | 68,683 | 50,355,184 | 31 | 733.2 | 35,463 |
| Homo sapiens | 136,807 | 94,737,518 | 12 | 692.5 | 35,991 |
| Mus musculus | 97,339 | 66,453,054 | 25 | 682.7 | 35,463 |
| Oryzias latipes | 62,241 | 52,260,064 | 31 | 839.6 | 27,915 |
| Rana temporaria | 41,969 | 29,764,708 | 31 | 709.2 | 37,231 |
| Taeniopygia guttata | 47,631 | 37,328,594 | 31 | 783.7 | 35,228 |
| Takifugu rubripes | 46,771 | 34,678,226 | 31 | 741.4 | 31,789 |
| Xenopus tropicalis | 44,556 | 32,002,685 | 31 | 718.3 | 33,494 |

### B. Coding DNA sequence (CDS) statistics

| Species | Number of sequences | Total length (nt) | Minimum length (nt) | Average length (nt) | Maximum length (nt) |
| --- | --- | --- | --- | --- | --- |
| Alligator mississippiensis | 48,217 | 100,115,535 | 96 | 2,076.4 | 104,151 |
| Anas platyrhynchos | 53,105 | 123,970,128 | 96 | 2,334.4 | 105,759 |
| Anolis carolinensis | 47,477 | 104,985,948 | 96 | 2,211.3 | 100,749 |
| Bos taurus | 64,900 | 133,203,668 | 87 | 2,052.4 | 106,266 |
| Bufo bufo | 38,156 | 81,652,685 | 96 | 2,140.0 | 101,790 |
| Chrysemys picta | 85,103 | 185,644,893 | 96 | 2,181.4 | 113,307 |
| Danio rerio | 94,111 | 216,615,131 | 33 | 2,301.7 | 95,364 |
| Gallus gallus | 68,754 | 151,270,192 | 96 | 2,200.2 | 106,392 |
| Homo sapiens | 146,337 | 298,877,873 | 8 | 2,042.4 | 107,976 |
| Mus musculus | 98,005 | 199,844,443 | 9 | 2,039.1 | 106,392 |
| Oryzias latipes | 62,289 | 156,991,137 | 96 | 2,520.4 | 83,748 |
| Rana temporaria | 42,090 | 89,362,325 | 96 | 2,123.1 | 111,681 |
| Taeniopygia guttata | 47,641 | 112,134,734 | 96 | 2,353.7 | 105,687 |
| Takifugu rubripes | 46,842 | 104,204,274 | 96 | 2,224.6 | 95,370 |
| Xenopus tropicalis | 44,634 | 96,149,612 | 96 | 2,154.2 | 100,485 |

Column	Meaning

`num_seqs`	The total number of sequences in the file.

`sum_len`	The combined length of all sequences in the file.

`min_len`	The length of the shortest sequence.

`avg_len`	The average length of the sequences.

`max_len`	The length of the longest sequence.

### Comparison of protein and CDS sequence statistics

The protein and CDS files show differences in the number of sequences and their sequence  because CDS files contain coding DNA sequences, whereas protein files contain the amino acid sequences translated from coding DNA.

Each codon consists of three nucleotides and generally specifies one amino acid. Stop codons, annotation conventions, and the inclusion or exclusion of particular sequence records can affect the exact relationship between these lengths.

For every species in this dataset, the total CDS length is greater than the total protein length. This is expected because DNA sequences contain nucleotides, while proteins contain amino acids. The numerical values use different units and should not be compared as though they represent the same type of measurement.

-------

### Activity goals:
- Prepare our data, we need the longest isoform, i.e one sequence per gene, with short and identical headers in the CDS and protein files.
- Clean and rename our sequences headers using seqkit, and create a document where we can keep track of the original header names.


### Additional Analysis of Protein and CDS Statistics

The SeqKit analysis was used to compare protein and
coding DNA sequence (CDS) statistics across 15 species.

The results indicate that CDS sequences are generally
longer than their corresponding protein sequences
because each amino acid is encoded by three nucleotides.

Differences in sequence counts may reflect differences
in genome annotations and transcript isoforms.

### Our species codes
| File name | Code |
| --- | --- |
| *Homo_sapiens* | homSap |
| *Mus_musculus* | musMus |
| *Bos_taurus* | bosTau |
| *Gallus_gallus* | galGal |
| *Taeniopygia_guttata* | taeGut |
| *Anas_platyrhynchos* | anaPla |
| *Anolis_carolinensis* | anoCar |
| *Alligator_mississippiensis* | allMis |
| *Chrysemys_picta* | chrPic |
| *Xenopus_tropicalis* | xenTro |
| *Rana_temporaria* | ranTem |
| *Bufo_bufo* | bufBuf |
| *Danio_rerio* | danRer |
| *Oryzias_latipes* | oryLat |
| *Takifugu_rubripes* | takRub |


### Filter and rename the sequences with seqkit

### Understanding codes first
>```bash
>seqkit stats NAMEOFYOURFILE
The code above give  statistical summary of your sequence file.

>```bash
>seqkit seq -n NAMEOFYOURFILE

The code Displays the names or identifiers of sequences in a FASTA file without displaying the actual DNA or protein sequences.

`head`: Displays the first 10 lines of a file by default.
To organize the comparative genomics analysis, unique species codes were assigned to each of the 15 species included in the dataset. These abbreviated identifiers provide a standardized naming system that simplifies file management, sequence identification, and downstream bioinformatics analysis.

Species codes are particularly useful when working with multiple genomic datasets because they allow each organism to be identified using a short, consistent label rather than its full scientific name.

To filter using seqkit, we need to clean up files and labelings. This is done by removing  psuedogenes and partial CDS. We assigned variables for species as "NAME" and code as "CODE"
```bash
while read -r NAME CODE; do
    seqkit grep -n -r -p "protein_id=" input_data/${NAME}_cds.fna \
        | seqkit grep -n -r -v -p "pseudo=true" -p "partial=" > analysis/${CODE}_complete.fna
done < input_data/species.txt
```



 The syntax above iterates through the species listed in species.txt, filters each species' CDS FASTA file to retain sequences with protein identifiers while excluding records annotated as pseudogenes or partial sequences, saves the filtered records under species-specific filenames, and generates summary statistics for all filtered FASTA files.

`seqkit grep` Searches and filters FASTA sequences

`-n` Searches the full sequence header

`-r` interprets search pattern as a regular expression

`-p` specifies the pattern to search for

`-v` inverts the match, excluding matching sequences

`|` sends output of one command into the next

`>` redirects final output into a new file


The first seqkit grep retains sequences containing protein_id= in their headers.
The second seqkit grep removes sequences containing pseudo=true or partial=.
This filtering reduces the number of potentially unsuitable coding sequences entering the downstream analysis.

The following commands inspect the original sequences and identify records marked as partial or pseudogenes.

###  Display partial CDS headers
```bash
seqkit grep -n -r -p "partial=" input_data/Homo_sapiens_cds.fna \
    | seqkit seq -n | head -n 3
```

### Display pseudogene headers
```bash
seqkit grep -n -r -p "pseudo=true" input_data/Homo_sapiens_cds.fna \
    | seqkit seq -n | head -n 3
```

The filtered file can then be checked using:
```bash
grep -c "pseudo=true" analysis/homSap_complete.fna
grep -c "partial=" analysis/homSap_complete.fna
```

Both commands are expected to return zero when the specified header patterns have been successfully excluded.
To compare the number of sequences before and after filtering:

```bash
seqkit stats input_data/Homo_sapiens_cds.fna \
    analysis/homSap_complete.fna
```
### 2b 
X2tab refilters sequences. This turns the FASTA into a table, one row per sequence. -n prints the header and -l prints the sequence length, so you get two columns. 
This code would only work for NCBI files because seqkit is made specifically for those files.
All of the outputs are around 20,000 genes. Some are less but this could be because those species are not as well annotated as the others. 


### 2c Rename the sequences, and save the original names
Before renaming the sequences, the original protein identifiers must be extracted and saved.

```bash
seqkit fx2tab -n analysis/${YOUR_VARIABLE}_longest.fna > analysis/${YOUR_VARIABLE}_original_headers.tmp
```

`seqkit fx2tab`: Converts FASTA sequences into a tabular format.
<br>
`-n`: Extracts only the sequence names without nucleotide sequences.

Redirect  the command output into a new file:

`analysis/${YOUR_VARIABLE}_longest.fna`: Input FASTA file containing the previously filtered sequences.

`${YOUR_VARIABLE}_original_headers.tmp`: Temporary file containing the original sequence identifiers.

### Rename headers using "seqkit replace"

```bash
seqkit replace -p '.+' -r ${CODE}_{nr} --nr-width 5 \
    analysis/${CODE}_longest.fna > analysis/${CODE}_new_ids_cds.fna
```
`-p '.+' (-pattern)`: specifies regular expression pattern you want to search for in the header ( `.+` makes it so the whole header is match)

`-r (-replacement)`: specifies replacement string that substitues whatever matched the `-p` pattern

`{nr}`: seqkit placeholder (i.e. where we add the gene number)

`--nr-width 5`: sets the number of digits for the record number (00001 vs 1)

### Pull the new headers out
```bash
seqkit seq -n analysis/${CODE}_new_ids_cds.fna > analysis/${CODE}_new_ids.tmp
```

### Join above into an index table
```bash
paste analysis/${CODE}_new_ids.tmp analysis/${CODE}_original_headers.tmp > analysis/${CODE}_headers_index.txt
```

### Clean up the .tmp (temporary) files
```bash
rm analysis/${CODE}_new_ids.tmp analysis/${CODE}_original_headers.tmp
```

### Translating the renamed CDS sequences into protein sequences

We translate the CDS rather than the entire genomic gene sequence because the CDS contains only the regions of DNA that encode a protein. In eukaryotes, genomic gene sequences contain both exons (coding regions) and introns (non-coding regions). Introns must be removed through RNA splicing before translation can produce the correct protein. If we translated the entire genomic gene sequence directly, the introns and other non-coding regions would disrupt the reading frame, potentially producing incorrect amino acid sequences, premature stop codons, or entirely different proteins. Therefore, CDS sequences are used because they represent the protein-coding regions in the correct order, allowing us to obtain the correct amino acid sequence.


`seqkit translate`: 

```bash
mkdir -p analysis/orthofinder/
seqkit translate analysis/${CODE}_new_ids_cds.fna > analysis/orthofinder/${CODE}_new_ids_protein.faa
```
EXPLAIN THE LOGIC OF THE WHOLE WORKFLOW

The workflow involves obtaining CDS sequences from multiple species, filtering out pseudogenes and partial sequences, and assigning new identifiers to the remaining sequences. The filtered CDS sequences are then translated into protein sequences using SeqKit, followed by generating sequence statistics to assess the data. Finally, the protein sequences are used as input for OrthoFinder to identify orthologous genes across species and investigate their evolutionary relationships.


### ORTHOFINDER

**Orthologs** are genes in different species that derived from the **same gene in their common ancestor**, separated by a speciation event.
[OrthoFinder](https://github.com/OrthoFinder/OrthoFinder) finds the orthologs among all our species in four main steps:

1. **All-vs-all search:** compares every protein against every protein of all the species (with DIAMOND, an homology tool similar to BLAST). This is the slowest step.
2. **Orthogroups:** groups the proteins that descend from a single gene in the common ancestor of all the species. An orthogroup can contain orthologs **and** paralogs.
3. **Gene trees:** builds a tree for each orthogroup.
4. **Species tree and orthologs:** infers a rooted species tree, and uses the gene trees to tell apart orthologs from paralogs, and to detect gene duplications.

Orthofinder requirements:
- FASTA proteosome input files
- One FASTA protein file for each species, directory containing FASTA files, a single .tar, .tar.gz, .tgz, or .zip archive, or directory containing archive files (.tar, .tar.gz, .tgz, .zip)
- Each file should contain the complete set of protein seq from that species’ genome
- If proteomes contain multiple isoforms, retain only the longest one

**To run Orthofinder:**

```bash
DEFINE VARIABLES:

WORKDIR="Mammals_Group_2"
INPUTDIR="input_data"
OUTDIR="output_data"
ANALYSISDIR="analysis"
SRCDIR="src"

orthofinder -f ${WORKDIR}/${ANALYSISDIR}/orthofinder -t 1
```
Run the sh command on bash terminal
```bash
sh orthofinder_script.sh
```
bash sh orthofinder_script.sh
```
seqkit stats analysis/*_longest.fna
seqkit stats analysis/orthofinder/*.faa
```
---

### Genome Project 04 Table
| Directory / file | What is inside? (your own words) | Number of files | Will we
use it? For which step? 

### Genome Project 04 Table

| Directory / File | What is inside? (your own words) | Number of files | Will we use it? For which step? |
|---|---|---|---|
| `Orthogroups/Orthogroups.tsv` | Lists orthogroups and their member genes across species. | 1 | Yes. Identify gene families and compare orthologs. |
| `Orthogroups/Orthogroups.GeneCount.tsv` | Shows the number of genes from each species in every orthogroup. | 1 | Yes. Identify potential gene losses and duplications. |
| `Orthogroups/Orthogroups_SingleCopyOrthologues.txt` | Lists orthogroups containing exactly one gene per species. | 1 | Yes. Select genes for positive-selection analysis in Project 5a. |
| `Orthogroups/Orthogroups_UnassignedGenes.tsv` | Lists genes that OrthoFinder could not assign to an orthogroup. | 1 | Optional. Investigate unassigned genes. |
| `Orthogroup_Sequences/` | Contains FASTA files with sequences grouped by orthogroup. | Varies | Optional. Review gene-family sequences. |
| `Single_Copy_Orthologue_Sequences/` | Contains protein FASTA files for single-copy orthogroups. | Varies | Yes. Retrieve proteins for MAFFT alignment in Project 5a. |
| `Gene_Trees/` | Contains phylogenetic trees inferred for individual gene families. | Varies | Optional. Examine evolutionary relationships. |
| `Resolved_Gene_Trees/` | Contains gene trees reconciled with the species tree. | Varies | Optional. Examine gene evolutionary histories. |
| `Species_Tree/` | Contains the inferred evolutionary tree of the analyzed species. | Varies | Yes. Prepare the phylogenetic tree for BUSTED in Project 5a. |
| `Orthologues/` | Contains files identifying orthologous genes between species. | Varies | Yes. Compare ortholog relationships. |
| `Gene_Duplication_Events/` | Contains information about inferred gene duplication events. | Varies | Optional. Study gene-family expansion. |
| `Comparative_Genomics_Statistics/` | Contains summary statistics from the comparative genomics analysis. | Varies | Yes. Summarize OrthoFinder results in the report. |
| `Phylogenetic_Hierarchical_Orthogroups/` | Contains hierarchical orthogroups inferred at evolutionary nodes. | Varies | Optional. Examine gene-family evolution. |
| `WorkingDirectory/` | Contains intermediate files generated during OrthoFinder processing. | Varies | Usually no. Mainly useful for troubleshooting. |
| `Log.txt` and `Citation.txt` | Contains the analysis log and software citation information. | 2 | Yes. Document methods, software, and troubleshooting. |
---
<br>
<br>



## NOMTHANDAZO NSINGO Day 4 : DIRECTORIES I ANALYZED ARE Phylogenetic_Hierarchical_Orthogroups and Phylogenetically_Misplaced_Genes

### 1.How would you filter the the data to get only rows with single copy orthologs present in ALL the species.

Filtering for Single-Copy Orthologs
Objective: Identify orthogroups containing exactly one gene from each of the 15 species.

# WORKFLOW 1: How to filter data to get only rows with Orthogroups present in all the species except your group of interest.
Workflow:

#a I would navigate to the Phylogenetic_Hierarchical_Orthogroups directory containing the hierarchical orthogroup TSV files.
#b I would identify the column corresponding to the group of interest (e.g., anaPla_new_ids_protein).
#c I would examine each orthogroup across all species, excluding the group of interest from the filtering process.
#d I would exclude orthogroups having multiple genes
#e I would  retain only orthogroups containing exactly one gene from each of the 15 species.


### 2. How to filter data to get only rows with Orthogroups present in all the species except your group of interest.
# Workflow2:

#a I would navigate to the Phylogenetic_Hierarchical_Orthogroups directory containing the hierarchical orthogroup TSV files.
#b I would identify the column corresponding to the group of interest (e.g., anaPla_new_ids_protein).
#c I would examine each orthogroup across all species, excluding the group of interest from the filtering process.
#d I would retain orthogroups with atleast one gene of interest in every species
#e I would save the filtered orthogroups into a new directory, keeping the original TSV structure and column headers.

# Dula's Workflow for Markdown Day 4 
## Workflow to filter data to get single copy orthologs present in all species
## There exists a file already that has all the single copy orthologues as gene names
1. Using the file (Orthogroups.GeneCount.tsv) we can extract the species column 
2. Using "awk" we can search for rows within the file for values equaling 1 (means only one copy) and filter out any that has more than 1 or 0 to create a new file
3. We can then use "wc" to count this new file. This should match the Orthogroup_SingleCopyOrthologues.txt (Ideally 15 for the 15 species)

## Workflow for filtering data to get only rows with Orthogroups present in all species
1. Using the Orthogroups.GeneCount.tsv we can use the species column to filter for Mammalian species
2. Want to keep a row if there is 0 genes in Mammalian group (homSap, musMus, bosTau) and every other species group has 1
3. Using awk again but defining a new variable for the Mammalian group (ex. GROUP= "homSap, musMus, bosTau") and use that variable as a filter for the header within the Orthogroup
4. Create a new file that has genes that are absent in Mammals but present in other groups(ex. absent_in_Mammals.tsv)
5. We can then filter the new file for columns that has Mammals and keep rows where there is a 0 for our group and all others having at least 1 
## Ciara Project 4 Workflow for Orthogroups_SingleCopyOrthologues.txt and Orthogroup_Sequences

**Orthogroups_SingleCopyOrthologues.txt:** lists Orthogroup IDs that has 1 gene copy in each species

**Orthogroup_Sequences:** has one FASTA file per orthogroup that contains protein sequences

1. Set up output directory 
2. Read list line by line
3. For each orthogroup ID from the list, create its corresponding filename (Orthogroup_ID.fa)
4. Locate the new file and copy it into the new directory
5. Count the number of files copied into the new directory and verify if it matches the total number of lines (IDs) in the Orthogroups_SingleCopyOrthologues.txt
6. Confirm if the FASTA files each contains 15 headers (1 for each of the 15 species)

---
<br>
<br>

## Jason's project 4 workflow:
Step 1: Examine the orthogroup gene count table
Open the orthogroup gene count dataset.
Identify the columns corresponding to each species.
Determine which columns contain orthogroup identifiers, gene counts, and total gene counts.
Confirm that each row represents an individual orthogroup.

Step 2: Evaluate gene copy numbers
Examine the gene count for each species within an orthogroup.
Determine whether every species contains exactly one gene copy.
Exclude orthogroups containing zero copies in any species.
Exclude orthogroups containing multiple copies in any species

Step 3: Apply filtering criteria
Retain orthogroups where every species has a gene count equal to 1.
Remove orthogroups where at least one species has a gene count different from 1.
Ensure that the filtering process evaluates all species columns rather than only selected species.

Step 4: Generate the filtered dataset
Save the retained orthogroups in a separate output file.
Suggested output filename: OG_single_copy_all.tsv.
Preserve the original orthogroup identifiers and species gene counts.
Verify that all retained orthogroups satisfy the single-copy requirement.

Expected Results:
The resulting dataset will contain orthogroups with exactly one gene copy in every species.These orthogroups represent candidate single-copy ortholog groups and can be used for downstream comparative genomic analyses, including evolutionary comparisons and phylogenetic studies.

# Genome Project: Part 5a. Positive selection Workflow
## Activity Goals:
- Write down the workflow for the following tasks:
Create a nucleotide for each single copy Orthogroup (gene family).
- Give each nucleotide filename a meaningful name: OG0000123_${GENEID}.
- Make the names in the tree and in the alignments identical.
- Run MAFFT and PAL2NAL to create a codon alignments for each Single Copy Orthogroup.


# Genome Project: Part 5a. Positive selection Workflow
## Activity Goals:
- Write down the workflow for the following tasks:
Create a nucleotide for each single copy Orthogroup (gene family).
- Give each nucleotide filename a meaningful name: OG0000123_${GENEID}.
- Make the names in the tree and in the alignments identical.
- Run MAFFT and PAL2NAL to create a codon alignments for each Single Copy Orthogroup

## Dula's Workflow for Markdown Day 5 assignment
### Workflow for getting nucleotide sequences from our corresponding species and species code
needed inputs: {SPECIES}_new_ids_cds.fna and {SPECIES}_headers_index.txt

commands: seqkit fx2tab to create a table with the headers from the headers index file and 	  combine with the cds.fna files 
Loop (while;read do) to loop it through each species 

outputs: A new file ending in a fasta suffix that has a gene and all 15 species orthologue nucleotide sequence within it. Similar to the #orthofinder output but nucleotides seq instead. 

1. we already have the file with the nucleotide sequences for each species, just the sequences are all combined
2. we want to separate each gene and create a new file for each gene that has the corresponding information from all 15 species
3. I think we would use the {SPECIES}_headers_index.txt file and use grep table command to create a new fasta file with renamed gene files
4. want to create ~5000 files that corresponds to a single gene and has all 15 species orthologs within the file 


<br>
<br>

## DAY 5: NOMTHANDAZO NSINGO: WORKFLOW ON HOW TO Retrieve Nucleotide Sequences for Single-Copy Orthogroups and Adding Gene Names


Workflow: 
1.	Locate the single-copy orthogroup sequences (They are in the analysis directory under Orthofinder)
2. Locate the original nucleotide sequences ( check on input_data directory, CDS coding sequences)
3. Use the header index files (already located in the analysis directory) to rename your files
4. Combine the nucleotide sequences from all 15 species into one FASTA file for that orthogroup.
5. Match protein sequences to nucleotide sequences:
Extract the corresponding CDS sequences.
6. Retrieve gene names and rename nucleotide FASTA files
7. Organize the final output: Save all nucleotide FASTA files in a new directory, with one file per single-copy orthogroup.



## Jason Looney md for genomics project 5a

### Workflow option
1. Locate Orthofinder's `Single_Copy_Orthologue_Sequences` directory containing protein FASTA files for each single-copy orthogroup (OG).
2. Locate the renamed CDS FASTA for each of the 15 species and the species-specific header index files created earlier in the project. Make sure protein and CDS headers use the same unique IDs.
3. For each OG, find the human protein sequence ID (`homSap_...`) and look up that ID in `homSap_headers_index.txt`.
4. Extract the value in `[gene=GENE_NAME]` from the human original NCBI header. Use this name to label the OG as `OG0000123_GENE_NAME` (or `UNANNOTATED` when absent). Human annotation is used consistently because it is generally more complete. Use OG00005_TTC8.fasta
5. Read each protein header in the OG and find the matching nucleotide CDS by exact ID in the corresponding species FASTA. Combine the 15 CDS records into one nucleotide FASTA for that OG, retaining identical sequence IDs.
6. Copy the original protein records to a new analysis directory; do not modify Orthofinder's originals. Remove terminal `*` from proteins and terminal `TAA`, `TAG`, or `TGA` from CDS with `seqkit replace`.
7. Align the cleaned proteins with `mafft --auto`. Convert each protein alignment plus its corresponding unaligned cleaned CDS into a codon alignment with PAL2NAL in FASTA format.
8. Inspect the codon alignments and confirm that IDs match the future species-tree tip labels before running HyPhy BUSTED in the next stage.

**Files and scripts**
- `scripts/06_prepare_files.sh`: produces `analysis/selection_analysis/cds_raw/`, `cds_clean/`, `protein_clean/`, and a log.
- `scripts/07_alignment.sh`: produces `protein_alignments/` and `codon_alignments/`.
- Expected example: `OG00005_TTC8.fasta` with `>allMis_04586`, `>anaPla_02808`, etc., followed by CDS sequences.

**Commands used**
cd ~/btec_640
git clone https://github.com/liaochenlanruo/PAL2NAL.git
chmod +x PAL2NAL/pal2nal.pl


**commands inside the workflow**
seqkit replace -s -p '\*$' -r '' input_protein.fa > protein_clean.fasta
seqkit replace -s -p '(?i)(TAA|TAG|TGA)$' -r '' input_cds.fasta > cds_clean.fasta
mafft --auto protein_clean.fasta > protein.aln
perl ~/btec_640/PAL2NAL/pal2nal.pl protein.aln cds_clean.fasta -output fasta > codon.fasta

**summary**
Once generated nucleotide FASTA files for each single-copy orthogroup are created, the sequences will be validated to ensure that each file contain 15 species, sequence identifiers are consistent between nucleotide and protein datasets. Stop codons will be removed from working copies without altering the original OrthoFinder files. Protein sequences will be aligned using MAFFT, then codon-aware nucleotide alignment using PAL2NAL. The codon alignments will be checked for ORF, missing sequence, internal stop codons, matching phylogenetic tree labels. Validated alignments will be organized by orthogroup ID and gene name for subsequent positive-selection analysis using HyPhy BUSTED.

## Amber's Workflow
Which will be your working directory for the selection analysis.
analysis/selection_analysis

Where are you going to put the input and output data generated in each step?

analysis/selection_analysis/input_data/
analysis/selection_analysis/output_data/

Assign this directories in the variables first
Single_Copy_Orthologue_Sequences
${SPECIES}_headers_index.txt    
homSap
All the files should start with the OG id generated by Orthofinder (ex. OG00050).

## Write down the workflow for the following tasks:
### 1. Create a nucleotide for each single copy Orthogroup (gene family).
Combine all CDS files into one file for each species (15 files per species) with that one file, going to use that in the loop to pull from the CDS files that are in input_data  

Ex. of command: cat file1.txt file2.txt file3.txt > combined.txt 
To make the above command a loop,
for file in *.txt; do
    cat "$file" >> /tmp/gene_family_nucleotide.txt
done
the *is the 15 files per species

Homo_sapiens_cds.fna - example of file  

seqkit fx2tab - creates table with inputs
### 2. Give each nucleotide filename a meaningful name: OG0000123_${GENEID}.fasta
Headers for files in Single_Copy_Orthoglogue_Sequences → OG ID

Make the names in the tree and in the alignments identical.

Create a loop using files in Single_Copy_Orthologue_Sequences

## Ciara's Project 5a Workflow

1. Open Single_Copy_Orthologue_Sequences to find single gene copies (OG fa files)
2. Inside each orthogroup files find the species headers (homSap, musMus, bosTau)
3. Open the header file for the species (hom_Sap_headers_index.txt)
4. Isolate the code inside [gene=] (gene=OR4F5)
5. Read every file in the orthofinder and extract all the coding sequences from each the species 
6. Save the extracted sequence as a new file: OG001234_OR4F5.fasta
7. In the OrthoFinder protein files, read through the sequences and remove all the “ * “ 
8. Read through each sequences again and verify if the end of the sequence is a stop codon (TAA, TAG, TGA) and remove them
9. Use MAFFT and PAL2NAL to align proteins

---


# script markdown
Step 1: Define directories and input files

Set the project directory to Mammals_Group_2.
Locate the Single_Copy_Orthologue_Sequences directory containing protein FASTA files generated by OrthoFinder.
Define separate directories for selection analysis, input data, and output data.
Identify the species-specific CDS files containing nucleotide sequences with shortened headers.
Create the required directories using mkdir -p.

---
# Markdown (genomics_project_05a)
## Script name: 06_prepare_files.sh
### This script takes every single-copy orthologs and creates a new FASTA file with the corresponding Gene ID and nucelotide sequence
#### This is very similar to already existing protein files (.fa) with corresponding gene IDs but instead of the protein sequences it is the nucleotide sequence
First we make new directories and sub-directories 

    - selection_analysis
       - input_data
       - output_data
We define new variables 
    - FILE = {Homo_sapiens_cds} 
  
We combine all the cds files to have a file with the longest sequence and short headers

```bash
cat ${ANALYSIS}/*_new_ids_cds.fna > ${IN}/all_species_cds.fna
# Example seqkit -n -i ${ORTHO_SC}/OG0001.fa . OG0001_headers.txt
````
Then we created a loop to get the list of sequences per OG


    -n flag prints the headers names
    -i keeps id before the first space
    
````bash 
for FILE in ${ORTHO_SC}/OG*; do
#Get orthogroup name from the file name using basename
OG=$(basename ${FILE} | sed 's/.fa//g')  #basename removes the folder path and sed removes the .fa leaving only the gene ID (ex. OG000005)
HUMAN_ID=$(seqkit seq -n -i ${FILE} | grep 'homSap') # keeps only human ones (ex homSap_00012)
    seqkit seq -n -i "${FILE}" > "${SEL}/${OG}_headers.txt" # saves all 15 IDs in the orthogroup to a list file
    seqkit grep -f ${SEL}/${OG}_headers.txt ${IN}/all_species_cds.fna > ${IN}/${OG}_nucleotide.fna
GENE=$(grep -w "${HUMAN_ID}" ${ANALYSIS}/homSap_headers_index.txt | grep -o 'gene=[^]]*' | sed 's/gene=//g')
mv ${IN}/${OG}_nucleotide.fna ${IN}/${OG}_${GENE}.fasta
done 
````
```` 
The key step is 

seqkit grep -f ${SEL}/${OG}_headers.txt ${IN}/all_species_cds.fna > ${IN}/${OG}_nucleotide.fna

This step pulls every sequence whose IDs is in that list out of the pooled CDS file. Because the proteins and the CDS share the same IDs, you get the 15 DNA sequences that match the 15 proteins in this orthogroup.
````
 <br>
 <br>

# Genome Project: Part 5b. Selection Analysis
### Project Question: Which genes evolved under positive selection in our group?

To answer it we will use ```BUSTED``` (Branch-site Unrestricted Statistical Test for Episodic Diversification) from ```HyPhy```.

| | File | Example |
| --- | --- | --- |
| Input 1 | Codon alignment (no stop codons, headers = species codes) | `OG0011263_GENENAME_final_aln.fasta` |
| Input 2 | Tree with `{Foreground}` labels (same names as the alignment!) | `mammalia_foreground.nwk` |
| Output | Results in JSON format | `OG0011263_GENENAME_busted.json` |

<br>
<br>

```bash
The command to run hyphy is:

hyphy CPU=2 busted \
--alignment OG0011263_final_aln.fasta \
--tree mammalia_foreground.nwk \
--branches Foreground \
--output OG0011263_busted.json
```

## Script:
```bash
#Define variables!

#loop through every alignment files
for FILE in ${ALIGNDIR}/*_final_aln.fasta; do
   PREFIX=$(basename ${FILE} | sed 's/_final_aln.fasta//g') #extract the prefix from each file name


#run hyphy busted for each alignment file
hyphy CPU=1 busted \
   --alignment ${FILE} \
   --tree ${TREE_FILE} \
   --branches Foreground \
   --output ${OUTDIR}/${PREFIX}_busted.json

   done     
```

## Genome Project 5A: Part 3a and 3b – Protein and Codon Alignment - Jason Looney

### Objective

The objective of the `07_alignment.sh` script is to generate codon alignments for each single-copy orthogroup identified by OrthoFinder. The script utilizes SeqKit, MAFFT, and PAL2NAL to process protein and coding DNA sequences (CDS), remove terminal stop codons, generate multiple sequence alignments, and prepare nucleotide alignments for downstream positive selection analysis using BUSTED in HyPhy.

### Step 1: Establish Directory Variables

Four variables are established to define the locations of the software, input files, and output files:

- `PAL2NAL`: Specifies the location of the PAL2NAL executable used to generate codon alignments.
- `ORTHODIR`: Contains the single-copy ortholog protein sequences previously generated by OrthoFinder.
- `CDS_DIR`: Contains the nucleotide coding sequences generated during the file preparation step.
- `SELECTION_DIR`: Defines the output directory where processed sequences and alignment files will be stored.

### Step 2: Create the Output Directory

```bash
mkdir -p ${SELECTION_DIR}
```

The `mkdir -p` command creates the `Alignment_data` directory if it does not already exist. This directory stores the intermediate protein and nucleotide sequences, protein alignments, codon alignments, and final formatted alignment files.

### Step 3: Generate an Orthogroup Prefix List

```bash
ls ${CDS_DIR} | sed 's/\.fasta$//' > ${SELECTION_DIR}/OG_prefix.txt
```

The `ls` command lists the files located within the CDS input directory. The `sed` command removes the `.fasta` extension from each matching filename. The resulting names are written to `OG_prefix.txt`, which is intended to provide the prefixes used to identify and process each orthogroup.

This file allows the script to automate the alignment process across multiple orthogroups rather than processing each gene individually.

### Step 4: Initiate the Orthogroup Processing Loop

```bash
while read -r PREFIX
do
```

A `while` loop reads each line from `OG_prefix.txt` and assigns its value to the variable `PREFIX`. Each iteration performs sequence preparation, protein alignment, codon alignment, and header formatting for an individual orthogroup.

### Step 5: Remove Terminal Stop Codons from Protein Sequences

```bash
seqkit replace -s -p '\*$' -r '' ${ORTHODIR}/${PREFIX}.fa \
    | seqkit sort -n > ${SELECTION_DIR}/${PREFIX}_protein_final.faa
```

SeqKit removes the terminal asterisk (`*`) representing a stop codon from each protein sequence.

- `-s`: Searches within the biological sequence.
- `-p '\*$'`: Identifies an asterisk at the end of the sequence.
- `-r ''`: Removes the identified character.
- `seqkit sort -n`: Sorts sequences according to their names.

The processed protein sequences are saved as `${PREFIX}_protein_final.faa`. Removing terminal stop codons prepares the protein sequences for alignment while preserving the original OrthoFinder files.

### Step 6: Remove Terminal Stop Codons from CDS Sequences

```bash
seqkit replace -s -p '(?i)(TAA|TAG|TGA)$' -r '' ${CDS_DIR}/${PREFIX}_*.fasta \
    | seqkit sort -n > ${SELECTION_DIR}/${PREFIX}_cds_final.fasta
```

SeqKit identifies and removes the three standard terminal nucleotide stop codons: `TAA`, `TAG`, and `TGA`.

The `(?i)` expression allows the search to be case-insensitive, while `$` restricts removal to the end of each sequence. The resulting nucleotide sequences are sorted by name to help maintain consistent ordering between the protein and CDS files.

The processed nucleotide sequences are saved as `${PREFIX}_cds_final.fasta`.

### Step 7: Generate Protein Alignments Using MAFFT

```bash
mafft --auto --quiet ${SELECTION_DIR}/${PREFIX}_protein_final.faa \
    > ${SELECTION_DIR}/${PREFIX}_protein.aln
```

MAFFT generates a multiple sequence alignment of the processed protein sequences for each orthogroup.

- `--auto`: Automatically selects an appropriate alignment strategy.
- `--quiet`: Reduces unnecessary terminal output.

The resulting protein alignment identifies conserved amino acid positions, substitutions, insertions, and deletions across the vertebrate species. This alignment serves as the reference for generating the corresponding codon alignment.

### Step 8: Generate Codon Alignments Using PAL2NAL

```bash
${PAL2NAL} ${SELECTION_DIR}/${PREFIX}_protein.aln \
    ${SELECTION_DIR}/${PREFIX}_cds_final.fasta \
    -output fasta > ${SELECTION_DIR}/${PREFIX}_codon_aln.fasta
```

PAL2NAL combines the aligned protein sequences generated by MAFFT with their corresponding unaligned nucleotide coding sequences to produce a codon-based nucleotide alignment.
Each amino acid position is represented by its corresponding three-nucleotide codon. Gaps in the protein alignment are represented by three nucleotide gaps (`---`), preserving the codon.
The `-output fasta` parameter specifies that the resulting codon alignment is saved in FASTA format for downstream analysis.
Codon alignments are necessary for distinguishing synonymous substitutions (dS) from nonsynonymous substitutions (dN) during positive selection analysis.

### Step 9: Standardize Sequence Headers

```bash
seqkit replace -p '_[0-9]+$' -r '' \
    ${SELECTION_DIR}/${PREFIX}_codon_aln.fasta \
    > ${SELECTION_DIR}/${PREFIX}_final_aln.fasta
```

SeqKit removes numerical identifiers from the end of each sequence header, leaving the abbreviated species name.

### Step 10: Complete the Orthogroup Loop

```bash
done < ${SELECTION_DIR}/OG_prefix.txt
```

The `done` command terminates the loop, while input redirection supplies the orthogroup prefix list. The workflow repeats for each entry until all listed orthogroups have been processed.

### Expected Output Files

| Output File | Description |
|---|---|
| `OG_prefix.txt` | List of prefixes used to process orthogroups |
| `${PREFIX}_protein_final.faa` | Protein sequences without terminal stop codons |
| `${PREFIX}_cds_final.fasta` | CDS sequences without terminal stop codons |
| `${PREFIX}_protein.aln` | Multiple protein sequence alignment generated by MAFFT |
| `${PREFIX}_codon_aln.fasta` | Codon alignment generated by PAL2NAL |
| `${PREFIX}_final_aln.fasta` | Final codon alignment with standardized species headers |