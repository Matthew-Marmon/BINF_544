




def bwt_generate(string):
    #
    
    # Append a unique end character to the string
    string += '$'
    suffix_array = sorted(range(len(string)), key=lambda i: string[i:]) 
    bwt = ''.join(string[i - 1] for i in suffix_array)
    
    return bwt