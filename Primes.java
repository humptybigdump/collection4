/**
 * This class provides methods to check for primes, and decompose
 * natural numbers into their primes.
 *
 * @author ugmom
 */
public final class Primes {
    /**
     * Checks if {@code candidate} is a prime number, by using a for loop.
     *
     * @param candidate is the number to be checked
     * @return true if prime, false otherwise
     */
    public static boolean isPrimeFor(int candidate) {
        if (candidate <= 1) {
            return false;
        }

        for (int i = 2; i < candidate; i++) {
            if (candidate % i == 0) {
                return false;
            }
        }
        return true;
    }

    /**
     * Checks if {@code candidate} is a prime number, by using a while loop.
     *
     * @param candidate is the number to be checked
     * @return true if prime, false otherwise
     */
    public static boolean isPrimeWhile(int candidate) {
        if (candidate <= 1) {
            return false;
        }

        int i = 2;
        while (i < candidate) {
            if (candidate % i == 0) {
                return false;
            }
            i++;
        }
        return true;
    }

    /**
     * Checks if {@code candidate} is a prime number, by using a do-while loop.
     *
     * @param candidate is the number to be checked
     * @return true if prime, false otherwise
     */
    public static boolean isPrimeDo(int candidate) {
        if (candidate <= 1) {
            return false;
        } else if (candidate == 2) {
            return true;
        }

        int i = 2;
        do {
            if (candidate % i == 0) {
                return false;
            }
            i++;
        } while (i < candidate);

        return true;
    }

    /**
     * Prints out every prime factor of a natural number.
     */
    public static void printPrimeFactors(int number) {
        if (number < 1) {
            return;
        }

        String factors = "";
        int i = 2;

        while (number > 1) {
            if (number % i == 0) {
                factors += "(" + i + ")";
                number = number / i;
            } else {
                i++;
            }
        }
        System.out.println(factors);
    }
}
