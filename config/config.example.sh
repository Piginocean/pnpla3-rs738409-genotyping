# Copy to config/config.sh and edit. Then: source config/config.sh
export PROJECT_ROOT=/path/to/project          # working directory for all outputs
export REFfile=/path/to/GRCh38.primary.fa     # reference FASTA (indexed with samtools faidx)
export GENOME_DIR=/path/to/STAR_index         # STAR genome index (GRCh38)
export ADAPTER_FA=/path/to/adapter.fa         # Trimmomatic adapter file
export TRIMMOMATIC_JAR=/path/to/trimmomatic-0.38.jar

# rs738409 (PNPLA3 I148M), GRCh38, forward strand. REF = C, ALT = G.
# Use "22:43928847-43928847" instead if your reference names contigs without "chr".
export REGION="chr22:43928847-43928847"
