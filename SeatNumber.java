package model;

/**
 * This record represents a seat number
 * @author ugmom
 */
public record SeatNumber(int roomNumber, int row, int column) {
}

/*
Records "ready-made" classes, all parameters are assigned to private and final attributes. They attributes
use the same name as the parameters.
The public constructor assigns the parameters to their respective attributes.

Has a getter for each attribute field, no setters because the attributes are final.
Pre-defined equals, hashCode and toString method.

Records remove boilerplate code.
If you want to read more: https://www.baeldung.com/java-record-keyword
 */
