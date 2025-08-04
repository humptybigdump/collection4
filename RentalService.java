package model;

/**
 * Represents a rental service.
 * @author ugmom
 */
public class RentalService {
    private static final int CUSTOMER_MAX = 100;

    private final String name;
    private double serviceFee;
    private final Customer[] customers;

    private int customerID;

    /**
     * Constructs a rental service.
     * @param name is the name.
     * @param serviceFee is the service fee.
     */
    public RentalService(String name, double serviceFee) {
        this.name = name;
        this.serviceFee = serviceFee;
        this.customers = new Customer[CUSTOMER_MAX];
        this.customerID = 0;
    }

    /**
     * Adds a customer.
     * @param customer is the customer.
     */
    public void addCustomer(Customer customer) {
        if (customerID >= CUSTOMER_MAX) {
            System.err.println("This rental service does not accept anymore customers!");
            return;
        }

        customers[customerID] = customer;
        customerID++;
    }

    /**
     * Gets the array of customers.
     * @return the array of customers.
     */
    public Customer[] getCustomers() {
        Customer[] deepCopy = new Customer[CUSTOMER_MAX];
        for (int i = 0; i < CUSTOMER_MAX; i++) {
            /*
            This check is necessary because the rest of the array is filled with null objects by default.
            For-Each is not adequate, because then we cannot access the indexes of deepCopy.

            This check for null will become pointless once we introduce lists.
             */
            if (customers[i] == null) {
                break;
            }
            deepCopy[i] = new Customer(customers[i]);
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
