package view;

import model.Customer;
import model.RentalService;

import java.util.List;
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

        //Since RentalService implements the Iterator and Iterable interface, we can use forEach loops
        for (Customer customer : service) {
            builder.append(String.format("%s has rented %s for %d days, and must pay %.2f€", customer.getName(),
                    customer.getRentedCar().getModel(), customer.getRentalDays(), customer.calculateRentalCost(service)));

            joiner.add(builder.toString());
            builder.setLength(0);
        }
        System.out.println(joiner);
    }
}
