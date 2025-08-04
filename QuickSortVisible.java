import Prog1Tools.IOTools;


public class QuickSortVisible {
	public static void main(String[] args) {
		int[] unsorted = {3,0,1,8,7,2,5,4,9,6};
		int[] sorted;

		printOutIntArray(unsorted);
		sorted = quickSortVisible(unsorted);
	}

	//Support Variables for Mergesort & quicksort:
	private static int[] a;
	private static int[] b;

	public static int[] quickSortVisible(int[] inputArray) {
		
		int n = inputArray.length;
		a = inputArray.clone(); //complete deep copy
		b = new int[n];

		//int randomPivotElement = (int) Math.random*n;
		quickSortSort(0, n - 1);

		return a;
	}

	private static void quickSortSort(int low, int high) {
				
		int i = low;
		int j = high;

		// pivot element in the middle of the list
		
		int indexOfPivot = low + ((high - low) / 2);
		//int indexOfPivot = low;  //alternative strategy  for determination of pivot
		
		int pivot = a[indexOfPivot];

		System.out.println("*************************");
		System.out.print("Quick Sorting with Pivot: ");
		printOutIntArrayWithFocus(a,low,high,indexOfPivot,indexOfPivot);

		// Divide into two lists.
		// left of pivot numbers that are smaller 
		// right of pivot numbers that bigger
		while (i <= j) {
			
			while (a[i] < pivot) {i=i+1;}
			while (a[j] > pivot) {j=j-1;}

			if (i <= j) {
				System.out.print("Exchanging:                    ");
				printOutIntArrayWithFocus(a,i,i,j,j);
				int temp = a[i];
				a[i] = a[j];
				a[j] = temp;
				if(a[i]==a[j] && a[i]==pivot){i = i+1;j=j-1;} 
				//i = i+1;j=j-1;
			}
		}

		// Recursiv call
		if (low < j)  {quickSortSort(low, j); }
		if (i < high) {quickSortSort(i, high);}
	}

	public static void printOutIntArray(int[] inputArray) {
		System.out.print("( ");

		for (int i = 0; i < inputArray.length; i++) {
			System.out.print(" " + inputArray[i] + " ");
		}

		System.out.println(" )");
	}

	public static void printOutIntArrayWithFocus(int[] inputArray, int beg,
												 int end) {
		System.out.print("( ");

		for (int i = 0; i < inputArray.length; i++) {
			if (i == beg) {
				System.out.print("[");
			} else {
				System.out.print(" ");
			}

			System.out.print(inputArray[i]);

			if (i == end) {
				System.out.print("]");
			} else {
				System.out.print(" ");
			}
		}

		System.out.print(" )");
		IOTools.readLine("    Weiter?");
	}

	public static void printOutIntArrayWithFocus(int[] inputArray, int beg,
												 int end, int beg2, int end2) {
		System.out.print("( ");

		for (int i = 0; i < inputArray.length; i++) {
			if(i == beg && beg==beg2){
				System.out.print("[[");
			}else if ((i == beg) ^ (i == beg2)) {
				System.out.print(" [");
			}
			else {
				System.out.print("  ");
			}

			System.out.print(inputArray[i]);

			if(i == end && end==end2){
				System.out.print("]]");
			}else if ((i == end) ^ (i == end2)) {
				System.out.print("] ");
			}else {
				System.out.print("  ");
			}
		}

		System.out.print(" )");
		IOTools.readLine("    Weiter?");
	}
}
