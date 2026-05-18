# Matthew Marmon 
#02/18/2025
# Description: This script will take in a fastq file and assemble the reads into a single sequence using a greedy algorithm.

import sys
from Bio import SeqIO
from Bio.Seq import Seq

def overlaps(a, b, min_length=3):
    start = 0  
    while True:
        start = a.find(b[:min_length], start)  # look for b's prefix in a
        if start == -1:  # no more occurrences to right
            return 0
        # check for suffix/prefix match
        if b.startswith(a[start:]):
            return len(a) - start
        start += 1  
def fastq_assemble_greedy(seqs):
    if isinstance(seqs, list):
        seqs_list = [Seq(seq) if isinstance(seq, str) else seq for seq in seqs]
    elif isinstance(seqs, str):
        seqs_list = [record.seq for record in SeqIO.parse(seqs, "fastq")]
    while len(seqs_list) > 1:
        max_overlap = 0
        best_pair = None
        for i, a in enumerate(seqs_list):
            for j, b in enumerate(seqs_list):
                if i != j:
                    overlap = overlaps(a, b, min_length=2) # min length of 2, for overlap
                    if overlap > max_overlap:
                        max_overlap = overlap
                        best_pair = (i, j)

        if max_overlap == 0:
            break  

        i, j = best_pair
        seqs_list[i] = seqs_list[i] + seqs_list[j][max_overlap:] # remove sequence from list
        seqs_list.pop(j)  # get rid of merged sequence

    for seq in seqs_list:
        print(str(seq))

        
    