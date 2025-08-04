package tipps;

import java.util.List;

public class NotMergeSort {

    List<Integer> list;

    public NotMergeSort(List<Integer> list) {
        this.list = list;
    }

    public void sort() {
        if (list.size() <= 1) {
            return;
        }
        if (list.size() == 2) {
            int temp = list.get(0);
            list.set(0, list.get(1));
            list.set(1, temp);
            return;
        }

        if (list.size() % 2 == 0) {
            NotMergeSort left = new NotMergeSort(list.subList(0, list.size() / 2));
            NotMergeSort right = new NotMergeSort(list.subList(list.size() / 2, list.size()));

            left.sort();
            right.sort();
        }
    }
}
