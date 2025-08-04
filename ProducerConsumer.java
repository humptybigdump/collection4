package waitnotify;

import java.util.LinkedList;
import java.util.Queue;

public class ProducerConsumer {

    private static final int MAX_SIZE = 5;

    private final Queue<Integer> queue;

    public ProducerConsumer() {
        this.queue = new LinkedList<>();
    }

    public synchronized void produce() throws InterruptedException {
        while (queue.size() == MAX_SIZE) {
            this.wait();
        }

        queue.add(4);
        System.out.println("Produce");
        this.notifyAll();
    }

    public synchronized int consume() throws InterruptedException {
        while (queue.isEmpty()) {
            this.wait();
        }

        System.out.println("Consume");
        this.notifyAll();
        return queue.remove();
    }
}