#Author: Matthew Marmon
#Date: 02/10/2025
import os
from Bio import SeqIO
from Bio import pairwise2
from Bio.pairwise2 import format_alignment

def sequence_similarity(seq1, seq2):
    alignments = pairwise2.align.globalxx(seq1, seq2, score_only=True)
    return alignments/max(len(seq1), len(seq2))
def fasta_removeredundants(file, idthreshold=0.95):
    unique_seqs = [] 
    nonredundant_seqs = [] 
    filepath = os.path.abspath(file)

    with open(filepath, "r") as file:
        seqs = list(SeqIO.parse(file, "fasta"))  
     

    for seq in seqs:
        is_unique = True
        for unique_seq in unique_seqs:
            if sequence_similarity(seq.seq, unique_seq.seq) >= idthreshold:
                is_unique = False
                break  # Stop checking if a match is found
        if is_unique:
            unique_seqs.append(seq) 
            nonredundant_seqs.append(seq)  

    
    output_file = filepath + ".nonredundant.fasta"
    with open(output_file, "w") as output_handle:
        SeqIO.write(nonredundant_seqs, output_handle, "fasta")
    return 1-(len(unique_seqs)/ len(seqs))
