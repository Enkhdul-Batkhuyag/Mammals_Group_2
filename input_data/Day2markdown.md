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



### Our species

Inside `input_data`, create a file named `species.txt` write down **ONLY** the scientific name per line:
(You can do this either with `nano` or with your VS_code mounted in Tule).



| Class | Species | Common name |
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

