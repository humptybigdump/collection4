package dto;

import java.util.List;
import java.util.Objects;

public class PersonDTO {

    private String name;
    private int age;
    private double money;
    private List<String> movies;

    public PersonDTO() {

    }

    public PersonDTO(String name, int age, double money, List<String> movies) {
        this.name = name;
        this.age = age;
        this.money = money;
        this.movies = movies;
    }

    public String getName() {
        return name;
    }

    public int getAge() {
        return age;
    }

    public double getMoney() {
        return money;
    }

    public List<String> getMovies() {
        return movies;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        PersonDTO personDTO = (PersonDTO) o;
        return age == personDTO.age &&
                Double.compare(personDTO.money, money) == 0 &&
                Objects.equals(name, personDTO.name) &&
                Objects.equals(movies, personDTO.movies);
    }

    @Override
    public int hashCode() {
        return Objects.hash(name, age, money, movies);
    }

    @Override
    public String toString() {
        return "PersonDTO{" +
                "name='" + name + '\'' +
                ", age=" + age +
                ", money=" + money +
                ", movies=" + movies +
                '}';
    }
}