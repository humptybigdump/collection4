import Prog1Tools.IOTools;

public class Sorting
{
    public static void main (String [] args)
    {
    	
        int[] unsorted;
        int[] sorted;

		//System.out.println("Time: " + System.currentTimeMillis());
		
       // printOutIntArray(unsorted);
        
		long startingTime = System.currentTimeMillis();
		     unsorted = generateNewRandomArray(10000000);
		long endingTime = System.currentTimeMillis();
        long timeDif = endingTime - startingTime;
        System.out.println("Time to setup Array in milli seconds: " + timeDif);
        
		//uncomment if a certain method should be executed.

        /*
        System.out.print("Bubble Sort: ");
        startingTime = System.currentTimeMillis();
        sorted = bubbleSort(unsorted);
        endingTime = System.currentTimeMillis();
        timeDif = endingTime - startingTime;
        System.out.println("Runtime in milli seconds: " + timeDif);
		*/
        
        System.out.print("Merge Sort: ");
        startingTime = System.currentTimeMillis();
        sorted = mergeSort(unsorted);
        endingTime = System.currentTimeMillis();
        timeDif = endingTime - startingTime;
        System.out.println("Runtime in milli seconds: " + timeDif);
       
		
        System.out.print("Quick Sort: ");
        startingTime = System.currentTimeMillis();
        sorted = quickSort(unsorted);
        endingTime = System.currentTimeMillis();
        timeDif = endingTime - startingTime;
        System.out.println("Runtime in milli seconds: " + timeDif);
        
    }

	/**
     * Method to generate a new random array. From Excercise Sheet 2
     */
    static int[] generateNewRandomArray (int lengthParameter)
    {
        int[] result = new int[lengthParameter];
        
        for(int i = 0; i< result.length;i++)
        {
            result[i] = (int)(Math.random()*1000000)+1;
        }
        return result;
    }

	public static int[] bubbleSort (int[] sequenceToBeSorted)
    {
        // declaration and initialization of return and auxiluary variables
        int[] result = sequenceToBeSorted.clone();
        int n = 0;
        int temp = 0;
        boolean changedSomething = false;
        //printOutIntArray(sequenceToBeSorted);
        
        // the actual sorting algorithm
        n = result.length - 1;
        do
        {
            changedSomething = false;
            for (int i = 0; i <= n - 1; i++)
            {
                if (result[i] > result[i + 1])
                {
                     // Ringtausch
                     temp = result[i];
                     result[i] = result[i + 1];
                     result[i + 1] = temp;
                     changedSomething = true;
                }
            }
            n = n - 1;
        } while (changedSomething && (n >= 1));
        
        return result;
    }

	//Support Variables for Mergesort & quicksort:
	private static int[] a;
	private static int[] b;
	
    public static int[] quickSort(int[] inputArray){
    	int n = inputArray.length;
		a = inputArray.clone(); //complete deep copy
		b = new int[n];

		//int randomPivotElement = (int) Math.random*n;
		quickSortSort(0,n-1);

		return a;
		
    }
    
	private static void quickSortSort(int low, int high) {
    int i = low, j = high;
    // pivot element in the middle of the list
    int indexOfPivot = low + (high-low)/2;
    int pivot = a[indexOfPivot];

    // Divide into two lists.
    // left of pivot numbers that are smaller 
    // right of pivot numbers that bigger
    while (i <= j) {
      while (a[i] < pivot) {i++;}
      while (a[j] > pivot) {j--;}

      if (i <= j) {
        int temp = a[i];
	    a[i] = a[j];
	    a[j] = temp;
        i++;
        j--;
      }
    }
    // Recursiv call
    if (low < j)
      quickSortSort(low, j);
    if (i < high)
      quickSortSort(i, high);
  }

	
	// Method for starting a merge Sort
	public static int[] mergeSort(int[] inputArray) {
		int n = inputArray.length;
		a = inputArray.clone(); //complete deep copy
		b = new int[n];

		//starting the actual Sorting algorithm
		mergesortSort(0, n - 1);
		return a;
	}

	// The function mergesort sorts a sequence a 
	// from the lower index lo the upper index hi 
	private static void mergesortSort(int lo, int hi) {
		// If the sequence contains at least 2 elements 
		if (lo < hi) {
			int m = (lo + hi) / 2; // Divide
			mergesortSort(lo, m);      // Sort 1. half
			mergesortSort(m + 1, hi);  // Sort 2. half
			merge(lo, m, hi);      // Conquer
		}
	}
	//Support Method for MergeSort
    public static void merge(int lo, int m, int hi) {
		int i = lo; //first index of 1st part
		int j = m + 1; //first index of 2nd part

		// Copy both halves of a into the auxiliary array b
		for (int k = lo; k <= hi; k++) {
			b[k] = a[k];
		}

		// Loop through all elements
		//  Each step copies one element back
		for (int k = lo; k <= hi; k++) {
			
			if (i > m) { // if no more element in first part
				a[k] = b[j];
				j = j + 1;
				//continue;
			}else if (j > hi) { // if no more element in second part
				a[k] = b[i];
				i = i + 1;
				//continue;
			}else if(b[i] < b[j]){ //if first part element is smaller
				a[k] = b[i];
				i = i + 1;
			}else{ //else (if) second element is smaller
				a[k] = b[j];
				j = j + 1;
			}
		}
	}

	public static void printOutIntArray(int[] inputArray){
		System.out.print("( " );
		for (int i = 0; i < inputArray.length; i++){
			System.out.print(inputArray[i] + " ");
		}
		System.out.println(" )" );
	}
}
