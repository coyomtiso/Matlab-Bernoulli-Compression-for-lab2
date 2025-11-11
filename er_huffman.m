
% Erdős–Rényi (ER) Random Graph Huffman Compression 
% Author: Joseph Mutiso 
% Course: ECE 2414 – Digital Communications Lab 2

clear; clc; close all;
rng(42);  

n = 50;     
p = 0.2;     
fprintf('--- ER Random Graph Compression (No Toolbox) ---\n');
fprintf('Vertices n = %d, p = %.2f\n\n', n, p);


adj = zeros(n);
for i = 1:n-1
    for j = i+1:n
        if rand() <= p
            adj(i,j) = 1;
            adj(j,i) = 1;
        end
    end
end


seq = adj(triu(true(n),1));
seq = seq(:)';          
m = length(seq);
fprintf('Extracted sequence length m = %d\n', m);


observed_freq = histcounts(seq, [0 1 2]) / m;
p0 = observed_freq(1);
p1 = observed_freq(2);
fprintf('Empirical probabilities: p0 = %.3f, p1 = %.3f\n', p0, p1);


if p0 >= p1
    codes = {'0','10'};  
else
    codes = {'10','0'};
end


idx = seq + 1;                
encoded_cells = codes(idx);   
encoded = [encoded_cells{:}]; 
compressed_length = length(encoded);
ratio = compressed_length / m;


H = -p*log2(p) - (1-p)*log2(1-p);
fprintf('Entropy H(p) = %.3f bits/symbol\n', H);
fprintf('Compressed length = %d bits, compression ratio = %.3f (expected ≈ %.3f)\n', ...
    compressed_length, ratio, H);


decoded = zeros(1, m);
i = 1;  
j = 1; 
L = length(encoded);

while i <= L && j <= m
    if encoded(i) == '0'
        
        decoded(j) = 0;
        i = i + 1;
    else
       
        if i+1 <= L && encoded(i) == '1' && encoded(i+1) == '0'
            decoded(j) = 1;
            i = i + 2;
        else
            error('Decoding error: unexpected bit pattern at position %d.', i);
        end
    end
    j = j + 1;
end


is_equal = isequal(seq, decoded);
fprintf('Lossless decoding verified: %d\n', is_equal);


figure;
spy(adj, 'k');
title(sprintf('Adjacency Matrix Spy Plot (n = %d, p = %.2f)', n, p));

figure;
G = graph(adj);
plot(G, 'Layout', 'force');
title('Erdős–Rényi Random Graph Visualization');

figure;
histogram(seq, 'BinEdges', [0 1 2]);
xlabel('Edge Presence (0 or 1)');
ylabel('Count');
title('Edge Distribution in ER Graph');
grid on;


