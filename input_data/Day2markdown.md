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

To open the file:
```bash
cat species.txt
wc -l species.txt
```
The command below allows us to test the script before we can run it. 
bash -n yourscript.sh
To save changes in the server:
```bash
Git pull (to download the latest changes from GitHub into local project)
Git add "file_name"
Git commit
Git push origin main
```


### Our species

Inside `input_data`, create a file named `species.txt` write down **ONLY** the scientific name per line:
(You can do this either with `nano` or with your VS_code mounted in Tule).



| Class | Species | Common name | Accession Number |
| --- | --- | --- |
| Mammals | *Homo sapiens* | Human |
| | *Mus musculus* | Mouse |
| | *Bos taurus* | Cow |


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
 - copy the genomic (.fna) and protein (.faa) files 

```bash
while read -r Species || [[ -n "$Species" ]]
    do 
    SP="${Species// /_}"
    datasets download genome taxon "${Species}" --reference --assembly-source RefSeq --include cds,protein --filename input_data/"${SP}".zip
    unzip -o input_data/"${SP}".zip -d input_data/"${SP}"
    echo "Downloading ${Species}..." 
    cp input_data/"${SP}"/ncbi_dataset/data/*/cds_from_genomic.fna input_data/"${SP}"_cds.fna    # "cp" command copies 
    cp input_data/"${SP}"/ncbi_dataset/data/*/protein.faa input_data/"${SP}"_protein.faa
done < input_data/species.txt
```
The command below allows us to test the script before we run it
``` bash

bash -n yourscript.sh
```

#Explaining  the logic of the workflow we  followed  to add the species name to `cds_from_genomic.fna` and `protein.faa`.
1After downloading and extracting the genome data for each species, the workflow copied the CDS and protein sequence files into the main input_data directory and renamed them using the species name.
2The variable SP replaced  spaces in the species name with underscores. For example, Homo sapiens became Homo_sapiens. This made it possible to use the species name as a consistent filename prefix
3The cp command meant copy
4Adding the species name to each filename prevented files from different species from having identical names. This made the sequence files easier to identify and organize for downstream bioinformatics analyses
5The process was repeated for every species listed in analysis/species.txt, producing a separate, clearly named CDS file and protein file for each species. 


Converting json file to a readable table. Concentrate the json files from 15 species to a single file. Use the 'cat' command to do this. We are able to use this command to do this because the NCBI directories have the same name. 

``` bash
cat input_data/*/ncbi_dataset/data/assembly_data_report.jsonl > output_data/all_assembly_reports.jsonl
dataformat tsv genome --inputfile output_data/all_assembly_reports.jsonl --fields accession,organism-name,assminfo-name,annotinfo-featcount-gene-protein-coding > output_data/genomes_summary.tsv

#Syntax for cat and dataformat
#Table 1 with accession number
#