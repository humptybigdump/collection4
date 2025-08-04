public class Racecondition implements Example {
    long value = 0;
    Object monitor = new Object();

    public void start() {
        long times = 10000000;
        Runnable a = () -> add(times);
        Thread t1 = new Thread(a);
        Thread t2 = new Thread(a);

        t1.start();
        t2.start();

        try {
            t1.join();
            t2.join();
        } catch (InterruptedException e) {
            e.printStackTrace();
        }
        System.out.println(value);
    }

    void add(long times) {
        for (long i = 0; i < times; i++) {
            value++;
        }
    }


    void synchronizedPlusPlus() {
        synchronized (monitor) {
            value++;
        }
    }
}
