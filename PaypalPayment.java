package PaymentTypes;

public class PaypalPayment implements Payment {
    public static final int MIN_LIMIT = 1;
    public static final String ERROR_MESSAGE = "The amount is under 1.";

    @Override
    public void processPayment(double payment) throws IllegalArgumentException {
        if (payment < MIN_LIMIT) {
            throw new IllegalArgumentException(ERROR_MESSAGE);
        }
    }
}
