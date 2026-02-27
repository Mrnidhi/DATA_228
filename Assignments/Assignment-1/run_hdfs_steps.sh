#!/bin/bash
set -e
set -x

echo "Copying data to namenode container..."
docker cp data/stanfordSentimentTreebank namenode:/tmp/

echo "Creating user directory..."
docker exec namenode hdfs dfs -mkdir -p /user/s

echo "Removing any existing file in case of retry..."
docker exec namenode hdfs dfs -rm -r -f /user/s/stanfordSentimentTreebank || true
docker exec namenode hdfs dfs -rm -r -f /user/s/data_processed || true

echo "Uploading data to HDFS..."
docker exec namenode hdfs dfs -put /tmp/stanfordSentimentTreebank /user/s/

echo "--- 1. Sort files based on file size ---"
docker exec namenode hdfs dfs -ls -h -S /user/s/stanfordSentimentTreebank

echo "--- 2. Create data_processed directory ---"
docker exec namenode hdfs dfs -mkdir /user/s/data_processed

echo "--- 3. Copy datasetSentences.txt and rename to sentences.txt ---"
docker exec namenode bash -c 'hdfs dfs -cp /user/s/stanfordSentimentTreebank/datasetSentences.txt /user/s/data_processed/sentences.txt'

echo "--- 4. Delete original datasetSentences.txt ---"
docker exec namenode hdfs dfs -rm /user/s/stanfordSentimentTreebank/datasetSentences.txt

echo "--- 5. Display last 20 lines of sentences.txt ---"
docker exec namenode bash -c 'hdfs dfs -cat /user/s/data_processed/sentences.txt | tail -n 20'

echo "--- 6. Count occurrences of word 'worst' (case-insensitively) ---"
docker exec namenode bash -c 'hdfs dfs -cat /user/s/data_processed/sentences.txt | grep -i worst | wc -l'

echo "Done HDFS tasks."
