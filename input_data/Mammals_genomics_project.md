# Genome Project: Mammals (Group 2) 



### Week 2 Activity goals:
- Download genomic data from NCBI with `datasets`, choosing **only** the files you need.
- Use a loop to download data for many species.
- Keep track of which genome you used for each species (All of this information should be written in the markdown document).
- Start exploring and understanding `seqkit` tool, [documentation](https://bioinf.shenwei.me/seqkit/) to manipulate your data. 
- Rename the files and the fasta headers using `seqkit`, get your file statiscs with `seqtkit`


<br>

### 1. Creating Directories
Create the `input_data`, `analysis` and `output_data` directories under `Mammals_Group2` subdirectory in `genomics_project` main directory

### 2. Creating .txt File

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

### 3. Downloading file from the NCBI dataset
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
We use Seqkit stat command  to summarise and make comparison between protein sequences and DNA sequences.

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








###.4 Checking which  genome  we used for each species?



###.5 Calculating Sequence Statistics Using SeqKit
We use Seqkit stat command  to summarise and make comparison between protein sequences and DNA sequences.
#.Syntax of seqkit stats
seqkit stats [OPTIONS] FILE.
(i)The  seqkit stats runs the statistics command.
(ii)[OPTIONS] specifies optional settings that control the output.
(ii)FILE is the input FASTA or FASTQ sequence file.


 Step-by-step tutorial
