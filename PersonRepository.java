package repository;

import java.util.*;

public class PersonRepository implements Repository<Person, UUID> {

    private Set<Person> database;

    public PersonRepository() {
        this.database = new HashSet<>();
    }

    @Override
    public Person create(Person person) {
        UUID uuid = UUID.randomUUID();
        person.setId(uuid);

        database.add(person);
        return person;
    }

    @Override
    public Person update(Person person) {
        if (person.getId() == null) {
            throw new IllegalArgumentException("Person doesn't have an id. Did you create one first?");
        }

        findById(person.getId())
                .ifPresentOrElse(p -> remove(p.getId()),
                                 () -> {
                                    throw new IllegalArgumentException("Person has an invalid id.");
                                 });
        return create(person);
    }

    @Override
    public Optional<Person> findById(UUID uuid) {
        return database.stream().filter(person -> person.getId().equals(uuid)).findAny();
    }

    @Override
    public List<Person> findAll() {
        return List.copyOf(database);
    }

    @Override
    public void remove(UUID uuid) {
        database.removeIf(person -> person.getId().equals(uuid));
    }
}