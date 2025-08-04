package model;

/**
 * This class represents a person
 * @author ugmom
 */
public class Person {
    private String name;
    private int age;

    /**
     * This constructs a person
     * @param name is the name of the person
     * @param age is the age of the person
     */
    public Person(String name, int age) {
        this.name = name;
        this.age = age;
    }

    //Reminder: Tutorial 4, overwrite Object::equals, or else you compare object references!
    @Override
    public boolean equals(Object other) {
        return this == other || other instanceof Person person && name.equals(person.name);
    }

    //Reminder: Tutorial 4, overwrite Object::toString, or else you get the object reference!
    @Override
    public String toString() {
        return this.name;
    }
}
