package repository;

import java.util.List;
import java.util.Optional;

public interface Repository<Entity, Id> {

    Entity create(Entity object);

    Entity update(Entity entity);

    Optional<Entity> findById(Id id);

    List<Entity> findAll();

    void remove(Id id);
}
