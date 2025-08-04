package view;

import model.Customer;
import model.RentalService;

import java.util.StringJoiner;

/**
 * Represents an interactable UI for rental services.
 * @author ugmom
 */
public class RentalUI {

    private final RentalService service;

    /**
     * Constructs the RentalUI.
     * @param service is the rental service.
     */
    public RentalUI(RentalService service) {
        this.service = service;
    }


    /**
     * Displays every information of all customers
     */
    public void printCustomerInfo() {
        StringBuilder builder = new StringBuilder();
        StringJoiner joiner = new StringJoiner(System.lineSeparator());
        Customer[] customers = service.getCustomers();

        for (Customer customer : customers) {
            /*
            This null check is necessary because our 100-length array is full of null objects by default.
            We will not need to do this once we introduce lists.
             */
            if (customer == null) {
                break;
            }

            builder.append(String.format("%s has rented %s for %d days, and must pay %.2f€", customer.getName(),
                    customer.getRentedCar().getModel(), customer.getRentalDays(), customer.calculateRentalCost(service)));

            joiner.add(builder.toString());
            builder.setLength(0);
        }
        System.out.println(joiner);
    }
}
