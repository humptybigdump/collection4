package model;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/**
 * Represents a rental service.
 * @author ugmom
 */
public class RentalService implements Iterable<Customer> {
    private static final int CUSTOMER_MAX = 100;
    private static final String MAX_CUSTOMER_ERROR = "This rental service does not accept anymore customers!";

    private final String name;
    private double serviceFee;
    private final List<Customer> customers;

    //Provides an iterator object
    @Override
    public Iterator<Customer> iterator() {
        return new CustomerIterator(0);
    }

    //Defines how the iterator behaves
    private class CustomerIterator implements Iterator<Customer> {

        //Represents the position of the pointer
        private int index;

        private CustomerIterator(int start) {
            index = start;
        }

        //Stop condition
        @Override
        public boolean hasNext() {
            return index < customers.size();
        }

        //Next step
        @Override
        public Customer next() {
            return customers.get(index++);
        }
    }

    /**
     * Constructs a rental service.
     * @param name is the name.
     * @param serviceFee is the service fee.
     */
    public RentalService(String name, double serviceFee) {
        this.name = name;
        this.serviceFee = serviceFee;
        this.customers = new ArrayList<>();
    }

    /**
     * Adds a customer.
     * @param customer is the customer.
     */
    public void addCustomer(Customer customer) {
        if (customers.size() >= CUSTOMER_MAX) {
            System.err.println(MAX_CUSTOMER_ERROR);
            return;
        }
        customers.add(customer);
    }

    /**
     * Gets the array of customers.
     * @return the array of customers.
     */
    public List<Customer> getCustomers() {
        List<Customer> deepCopy = new ArrayList<>();

        for (Customer customer : customers) {
            deepCopy.add(new Customer(customer));
        }

        return deepCopy;
    }

    /**
     * Calculates the rental cost of a car under this service.
     * @param car is the car.
     * @param rentalDays are the rental days.
     * @return the rental cost
     */
    public double calculateRentalCost(Car car, int rentalDays) {
        double totalCost = car.getPricePerDay() * rentalDays;

        if (rentalDays > 7) {
            totalCost -= totalCost * 0.1;
        }

        return totalCost + serviceFee;
    }

    /**
     * Gets the service fee.
     * @return the service fee.
     */
    public double getServiceFee() {
        return serviceFee;
    }

    /**
     * Sets the service fee.
     * @param serviceFee is the new service fee.
     */
    public void setServiceFee(double serviceFee) {
        if (serviceFee < 0) {
            return;
        }
        this.serviceFee = serviceFee;
    }

    /**
     * Gets the name of the rental service.
     * @return the name of the rental service.
     */
    public String getName() {
        return this.name;
    }
}
