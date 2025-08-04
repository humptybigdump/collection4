package lists;

public class SimpleLinkedList {
    private Node head;

    public SimpleLinkedList() {
        head = null;
    }

    public void addFirst(int data) {
        if (head == null) {
            head = new Node(data, null);
        } else {
            head = new Node(data, head);
        }
    }

    public void addLast(int data) {
        if (head == null) {
            head = new Node(data, null);
        } else {
            Node currentNode = head;
            while (currentNode.getNext() != null) {
                currentNode = currentNode.getNext();
            }
            currentNode.setNext(new Node(data, null));
        }

    }

    public void remove(int data) {
        if (head == null) {
            return;
        }

        //The first element has the data we want
        if (head.getData() == data) {
            //If head.next is null, then I am the only element of this list
            if (head.getNext() == null) {
                head = null;
            } else {
                head = head.getNext();
            }
            return;
        }

        Node current = head;
        //Search for the element with the same data
        while (current.getNext() != null && current.getNext().getData() != data) {
            current = current.getNext();
        }

        //If current is the last element and the next one does not match then stop
        if (current.getNext() == null) {
            return;
        }

        current.setNext(current.getNext().getNext());
    }

    public int get(int index) {
        //List is empty
        if (head == null) {
            return -1;
        }

        Node current = head;

        for (int i = 0; i < index; i++) {
            current = current.getNext();
        }

        return current.getData();
    }

}
