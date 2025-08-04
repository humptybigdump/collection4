package model.comparator;

import model.TreeNode;

import java.util.Comparator;

/**
 * Compares the probability values.
 *
 * @author ugmom
 */
public class ProbabilityComparator implements Comparator<TreeNode> {

    @Override
    public int compare(TreeNode o1, TreeNode o2) {
        return Double.compare(o2.getProbability(), o1.getProbability());
    }
}
