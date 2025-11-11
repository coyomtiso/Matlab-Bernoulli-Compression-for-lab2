%% Bernoulli Sequence Huffman Compression.
clear; clc; close all;
rng(42);
n = 5000;
p = 0.2;
fprintf('--- Bernoulli Sequence Compression (Custom Huffman) ---\n');
fprintf('Sequence length n = %d, p = %.2f\n\n', n, p);

seq = double(rand(1, n) <= p);


observed_freq = histcounts(seq, [0 1 2]) / n;
p0 = observed_freq(1);
p1 = observed_freq(2);
fprintf('Empirical probabilities: p0 = %.3f, p1 = %.3f\n', p0, p1);


if p0 >= p1
    codes = {'0', '10'};  
else
    codes = {'10', '0'};
end


encoded = '';
for k = 1:length(seq)
    if seq(k) == 0
        encoded = [encoded, codes{1}];
    else
        encoded = [encoded, codes{2}];
    end
end

compressed_length = length(encoded);
ratio = compressed_length / n;


H = -p*log2(p) - (1-p)*log2(1-p);
fprintf('Entropy H(p) = %.3f bits/symbol\n', H);
fprintf('Compression ratio = %.3f (expected ≈ %.3f)\n', ratio, H);


decoded = zeros(1, n);
i = 1; j = 1;
while i <= length(encoded)
    if encoded(i) == '0'
        decoded(j) = 0;
        i = i + 1;
    else
        decoded(j) = 1;
        i = i + 2; 
    end
    j = j + 1;
end

fprintf('Lossless decoding verified: %d\n', isequal(seq, decoded));


figure;
bar([p0 p1]);
xlabel('Symbol'); ylabel('Probability');
title('Empirical Symbol Probabilities');
set(gca, 'XTickLabel', {'0','1'});

figure;
stem(double(encoded(1:50) == '1'));
title('First 50 Encoded Bits (Custom Huffman Output)');
xlabel('Index'); ylabel('Bit Value');
grid on;
