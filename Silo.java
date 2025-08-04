public class Silo implements StorageField {
    private int amount;

    @Override
    public String getSymbol() {
        return "S";
    }

    @Override
    public int getAmount() {
        return this.amount;
    }

    @Override
    public void setAmount(int amount) {
        this.amount = amount;
    }

    @Override
    public StorageField asStorageField() {
        return this;
    }

    @Override
    public boolean canStore(String plant) {
        return plant.equals("wheat");
    }
}
