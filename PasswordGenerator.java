public class PasswordGenerator
{
	public static void main(String[] args)
	{
		String validSymbols = "abcdefghijklmnopqrstuvwxyz1234567890():§$ABCDEFGHIJKLMNOPQRSTUVWXYZ";
		char[] validChars = validSymbols.toCharArray();
		String newPassword = "";

		//replace the for loop with a method call to your method
		//assign (save) the value to the variable newPassword
		for(int i = 0; i < 8; i++)
		{
			newPassword = newPassword + validChars[(int)(Math.random()*validChars.length)];
		}
		System.out.println(newPassword);
	}

	//declare (create/write) the method generateNewPassword(...) here
	/*
	 * 	- The method has one Parameter: char[] validChars
	 *  - The method return a: String
	 */

	
}


 /*
  * 
  * This task is just for practicing programming with methods.
  * Add the method generateNewPassword(char[] validChars) to the program:
  * 	The method returns a String.
  * 	Before adding functionality make sure that the program is compilable!!! (-> return statement)
  * 	Copy the whole for-loop into the new method and delete it from the main method.
  * 	Complete the method so that you can compile it again.
  * Call your new method in the main method.
  * The final step is to save the value of the method generateNewPassword int the variable newPassword.
  * The System.out.println(newPassword) statement in the main method should print out the new random generated Password.
  */
