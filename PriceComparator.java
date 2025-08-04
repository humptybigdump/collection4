import java.util.Comparator;

/**
 * Represents a price comparator.
 * @param <T> are items {@link Item}
 */
public class PriceComparator<T extends Item> implements Comparator<T> {

    @Override
    public int compare(T firstItem, T secondItem) {
        /*
        If you read the documentation of compare, the return value represents:
         - negative integer: first < second
         - zero: first = second
         - positive integer: first > second
        */
        return Double.compare(firstItem.getPrice(), secondItem.getPrice());
    }
}
