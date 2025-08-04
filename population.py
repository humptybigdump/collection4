import random

from scipy.stats import multinomial

from gene import Gene


class Population:
    def __init__(self, alphabet, individuals=None, size=None, gene_length=None):
        self.genes = individuals if individuals else [Gene(alphabet, length=gene_length) for _ in range(size)]
        self.alphabet = alphabet
        self.fitness = None
        self.selection_probabilities = None

    def __getitem__(self, i):
        return self.genes[i]

    def __len__(self):
        return len(self.genes)

    def replicate(self, cross_rate, mutation_rate):
        return Population(individuals=[self.replicate_gene(cross_rate, mutation_rate) for _ in range(len(self))],
                          alphabet=self.alphabet)

    def replicate_gene(self, cross_rate, mutation_rate):
        gene = self.select_gene()

        if random.random() < cross_rate:
            gene = self.crossover(gene, self.select_gene())

        gene.mutate(mutation_rate)

        return gene

    def select_gene(self):
        if not self.selection_probabilities:
            normalized_fitness = self.normalize_fitness(self.fitness)
            self.selection_probabilities = [(fit / sum(normalized_fitness)) for fit in normalized_fitness]
        selection_idx = list(multinomial.rvs(n=1, p=self.selection_probabilities)).index(1)
        return self[selection_idx]

    def crossover(self, gene, other_gene):
        cross_position = random.choice(range(len(gene)))
        crossed_code = gene.genetic_code[:cross_position] + other_gene.genetic_code[cross_position:]
        return Gene(alphabet=self.alphabet, genetic_code=crossed_code)

    def evaluate(self, environment):
        for gene in self.genes:
            gene.evaluate(environment)
        self.fitness = [individual.fitness for individual in self.genes]

    @staticmethod
    def normalize_fitness(fitness):
        assert max(fitness) != min(fitness), "max = min"
        return [(fit - min(fitness)) / (max(fitness) - min(fitness)) for fit in fitness]
