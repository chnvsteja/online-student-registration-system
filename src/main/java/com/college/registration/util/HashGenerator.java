package com.college.registration.util;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/**
 * Command-line helper that prints a BCrypt hash, for creating an administrator row by hand.
 * Run in Eclipse: right-click this file &gt; Run As &gt; Java Application, type a password, copy the hash.
 * Usage from a shell: pass the password as the first argument.
 */
public final class HashGenerator {

    private HashGenerator() {
    }

    public static void main(String[] args) {
        String password;
        if (args.length > 0) {
            password = args[0];
        } else if (System.console() != null) {
            char[] chars = System.console().readPassword("Password to hash: ");
            password = new String(chars);
        } else {
            System.out.print("Password to hash: ");
            password = new java.util.Scanner(System.in).nextLine();
        }
        if (!ValidationUtil.isStrongPassword(password)) {
            System.out.println("Refusing: password must be 8-72 characters with letters and digits.");
            return;
        }
        System.out.println("BCrypt hash (copy everything on the next line):");
        System.out.println(new BCryptPasswordEncoder(10).encode(password));
    }
}
