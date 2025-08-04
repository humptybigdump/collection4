public class Person {
    private String name;
    private int age;

    public Person(String name, int age) {
        this.name = name;
        this.age = age;
    }

    public String getName() {
        return name;
    }
    public int getAge() {
        return age;
    }
    public void setName(String name) {
        this.name = name;
    }
    public void setAge(int age) {
        this.age = age;
    }

    @Override
    public String toString() {
        return String.format("%s is %d years old.", name, age);
    }

    @Override
    public boolean equals(Object other) {
        return this == other || other instanceof Person person && name.equals(person.name) && age == person.age;
    }
}
