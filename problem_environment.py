class ProblemEnvironment:
    def __init__(self, bit_length, lower_bound, upper_bound):
        self.bit_length = bit_length
        self.gene_length = sum(bit_length)
        self.lower_bound = lower_bound
        self.upper_bound = upper_bound

    @property
    def num_params(self):
        return len(self.bit_length)

    def range(self, i):
        return self.upper_bound[i] - self.lower_bound[i]

    def decode_params(self, gene):
        return [self.decode(gene, i) for i in range(self.num_params)]

    def decode(self, gene, i):
        value = self.param_value(gene=gene,
                                 start=sum(self.bit_length[0:i - 1]),
                                 length=self.bit_length[i])
        max_value = 2**self.bit_length[i] - 1
        return self.lower_bound[i] + (self.range(i) * value / max_value)

    def param_value(self, gene, start, length):
        return int(gene.genetic_code[start:start + length], 2)

    def evaluate(self, gene):
        return f(self.decode_params(gene))


def f(x):
    return -sum([x_i ** 2 for x_i in x])