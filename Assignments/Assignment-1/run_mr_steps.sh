#!/bin/bash
set -e
set -x

echo "Copying java files to namenode..."
docker cp WordCount.java namenode:/tmp/
docker cp WordMapper.java namenode:/tmp/
docker cp SumReducer.java namenode:/tmp/

echo "Compiling Java files..."
docker exec namenode bash -c 'cd /tmp && javac -classpath $(hadoop classpath) -d . WordCount.java WordMapper.java SumReducer.java'

echo "Creating JAR file..."
docker exec namenode bash -c 'cd /tmp && jar cf wc.jar WordCount*.class WordMapper*.class SumReducer*.class'

echo "Cleaning up previous output directory..."
docker exec namenode hdfs dfs -rm -r -f /user/s/output || true

echo "Running Hadoop MapReduce Word Count Job..."
docker exec namenode bash -c 'cd /tmp && hadoop jar wc.jar WordCount /user/s/data_processed/sentences.txt /user/s/output'

echo "Displaying first 20 rows of output..."
docker exec namenode bash -c 'hdfs dfs -cat /user/s/output/part-r-00000 | head -n 20 || hdfs dfs -cat /user/s/output/part-00000 | head -n 20'

echo "Copying part-r-00000 out to host..."
docker exec namenode bash -c 'hdfs dfs -copyToLocal -f /user/s/output/part-r-00000 /tmp/part-00000 || hdfs dfs -copyToLocal -f /user/s/output/part-00000 /tmp/part-00000'
docker cp namenode:/tmp/part-00000 ./part-00000

echo "Done MapReduce Tasks."
