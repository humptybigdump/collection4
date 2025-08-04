package command;

import model.InformationGain;
import model.SussySorter;
import model.files.Tag;
import model.TreeNode;
import model.files.types.Document;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.TreeMap;

/**
 * Represents the "run" command.
 *
 * @author ugmom
 */
final class RunCommand implements Command {
    private static final double MIN_IG = 0.001;
    private static final String UNDEFINED_VALUE = "undefined";
    private static final String ERROR_ARGUMENT_LENGTH = "Wrong amount of arguments (required: %d)";
    private static final String ERROR_INVALID_ARGUMENT = "Invalid argument (received: %s)";
    private static final String ERROR_NO_FILE_FOUND = "There is no file associated with ID %d";


    @Override
    public CommandResult execute(SussySorter model, String[] commandArguments) {

        if (commandArguments.length != 1) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_ARGUMENT_LENGTH.formatted(1));
        }

        int listId;
        try {
            listId = Integer.parseInt(commandArguments[0]);
        } catch (NumberFormatException e) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_INVALID_ARGUMENT.formatted(commandArguments[0]));
        }

        List<Document> documents = model.getDocuments(listId);
        if (documents == null) {
            return new CommandResult(CommandResultType.FAILURE, ERROR_NO_FILE_FOUND.formatted(listId));
        }

        Set<Tag> allTags = getAllTags(documents);
        TreeNode root = new TreeNode(documents, null, 0);
        root.isRoot();

        evaluateUndefinedTags(documents);
        buildTreeRecursive(root, new HashSet<>(allTags), root.getData(), documents);
        evaluateIg(root);
        return new CommandResult(CommandResultType.SUCCESS, root.printTree(allTags));
    }

    private void evaluateUndefinedTags(List<Document> allDocuments) {
        Set<Tag> allTags = getAllTags(allDocuments);
        addUndefined(allDocuments, allTags);
    }

    private void evaluateIg(TreeNode previousNode) {
        if (previousNode.getChildren().isEmpty()) {
            List<Document> filteredDocuments = previousNode.getFilteredDocuments();
            double ig = InformationGain.calculate(filteredDocuments, previousNode.getTag());
            previousNode.setIg(ig);
            return;
        }

        for (TreeNode currentNode : previousNode.getChildren()) {
            List<Document> filteredDocuments = currentNode.getFilteredDocuments();
            double ig = InformationGain.calculate(filteredDocuments, currentNode.getTag());
            currentNode.setIg(ig);
            evaluateIg(currentNode);
        }
    }

    private void addUndefined(List<Document> allDocuments, Set<Tag> allTags) {
        for (Document document : allDocuments) {
            for (Tag tag : allTags) {
                if (!document.getTags().containsValue(tag) && !document.getTags().containsKey(tag.getTagName())) {
                    document.addUndefinedTag(new Tag(tag.getTagName(), UNDEFINED_VALUE));
                }
            }
        }
    }

    private void buildTreeRecursive(TreeNode currentNode, Set<Tag> tags, List<Document> nodeData, List<Document> allDocuments) {
        if (nodeData.size() <= 1 || dataHasNoTags(currentNode) || tags.isEmpty()) {
            return;
        }

        TreeMap<Double, String> informationGain = InformationGain.igMap(tags, nodeData);
        if (informationGain.firstKey() < MIN_IG) {
            informationGain.remove(informationGain.firstKey());
            return;
        }

        if (!informationGain.isEmpty()) {
            String bestTag = informationGain.firstEntry().getValue();
            Set<String> bestTagValues = getAllTagValues(nodeData, bestTag);

            for (String tagValue : bestTagValues) {
                List<Document> filteredDocuments = new ArrayList<>();
                for (Document document : nodeData) {
                    if (document.getTags().containsKey(bestTag) && document.getTags().get(bestTag).getTagValue().equals(tagValue)) {
                        filteredDocuments.add(document);
                    } else if ((tagValue.equals(UNDEFINED_VALUE)
                            && document.getUndefinedTags().contains(new Tag(bestTag, UNDEFINED_VALUE)))) {
                        filteredDocuments.add(document);
                        tags.addAll(document.getTags().values());
                    }
                }
                double probability = InformationGain.probabilityTags(filteredDocuments, allDocuments);
                TreeNode childNode = new TreeNode(filteredDocuments, new Tag(bestTag, tagValue), probability);
                currentNode.addChild(childNode);
                tags.remove(new Tag(bestTag, tagValue));
                buildTreeRecursive(childNode, tags, childNode.getData(), allDocuments);
            }
        }
    }

    private boolean dataHasNoTags(TreeNode currentNode) {
        List<Document> data = currentNode.getData();

        for (Document document : data) {
            if (!document.getTags().isEmpty()) {
                return false;
            }
        }
        return true;
    }

    private Set<Tag> getAllTags(List<Document> documents) {
        Set<Tag> allTags = new HashSet<>();

        for (Document document : documents) {
            allTags.addAll(document.getTags().values());
        }
        return allTags;
    }

    private Set<String> getAllTagValues(List<Document> documents, String tagName) {
        Set<String> tagValues = new HashSet<>();

        for (Document document : documents) {
            if (document.getTags().containsKey(tagName)) {
                tagValues.add(document.getTags().get(tagName).getTagValue());
            } else {
                tagValues.add(UNDEFINED_VALUE);
            }
        }
        return tagValues;
    }

}
