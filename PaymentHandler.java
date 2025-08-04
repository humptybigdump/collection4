import PaymentTypes.CreditCardPayment;
import PaymentTypes.Payment;
import PaymentTypes.PaypalPayment;

import java.util.InputMismatchException;
import java.util.Scanner;

public class PaymentHandler {

    private static final String PAYMENT_TYPE_REQUEST_MESSAGE = "Enter type of payment (credit/paypal): ";
    private static final String PAYMENT_TYPE_ERROR = "The payment type is not recognized.";
    private static final String PAYMENT_AMOUNT_REQUEST_MESSAGE = "Enter payment amount: ";
    private static final String PAYMENT_AMOUNT_FORMAT_ERROR = "The amount is not a number.";
    public static final String PAYMENT_FORMAT_ERROR = "This amount cannot be paid!";
    public static final String PAYMENT_TYPE_CREDIT = "credit";
    public static final String PAYMENT_TYPE_PAYPAL = "paypal";
    public static final String PAYMENT_SUCCESS_MESSAGE = "Payment successful!";

    public void start() {
        Scanner scanner = new Scanner(System.in);
        System.out.println(PAYMENT_TYPE_REQUEST_MESSAGE);

        Payment payment = createPayment(scanner);
        if (payment == null) {
            System.out.println(PAYMENT_TYPE_ERROR);
            return;
        }

        System.out.println(PAYMENT_AMOUNT_REQUEST_MESSAGE);
        double paymentAmount;
        try {
            paymentAmount = scanner.nextDouble();
        } catch (InputMismatchException notANumberError) {
            System.out.println(PAYMENT_AMOUNT_FORMAT_ERROR);
            return;
        }
        scanner.close();

        try {
            payment.processPayment(paymentAmount);
        } catch (IllegalArgumentException faultyPayment) {
            System.out.println(faultyPayment.getMessage() + System.lineSeparator() + PAYMENT_FORMAT_ERROR);
        }
        System.out.println(PAYMENT_SUCCESS_MESSAGE);
    }

    private static Payment createPayment(Scanner scanner) {
        return switch (scanner.nextLine().toLowerCase().trim()) {
            case PAYMENT_TYPE_CREDIT -> new CreditCardPayment();
            case PAYMENT_TYPE_PAYPAL -> new PaypalPayment();
            default -> null;
        };
    }
}
