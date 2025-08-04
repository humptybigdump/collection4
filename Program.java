package model.files.types;

import model.files.Tag;

import java.util.Map;

/**
 * This class represents a program file.
 *
 * @author ugmom
 */
public class Program extends Document {
    private static final String EXECUTABLE_TAG = "executable";
    private static final String DEFINED_TAG_VALUE = "defined";

    /**
     * Constructs a new program file.
     * @param fileName is the file name.
     * @param type is the type of file.
     * @param tags are the tags associated to this file.
     * @param accessCount is the amount of times this file was accessed.
     */
    public Program(String fileName, String type, Map<String, Tag> tags, int accessCount) {
        super(fileName, type, tags, accessCount);
        tags.put(EXECUTABLE_TAG, new Tag(EXECUTABLE_TAG, DEFINED_TAG_VALUE));
    }
    
    
}
