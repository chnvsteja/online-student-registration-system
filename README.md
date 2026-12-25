# Online Student Registration System

A Java web application for student registration and course enrollment, with student and administrator portals.

**[Open the live application](https://student-registration-postgres-teja.onrender.com/)**

The application is hosted on Render. The source in this branch is the PostgreSQL version used by the live deployment. The `main` branch contains the original MySQL version. Free Render services may take time to wake after inactivity. The current free database expires on **24 January 2027**; export any needed data before expiry.

## Features

- Student registration, login, profile, course enrollment, and enrollment history.
- Administrator management of students, departments, courses, enrollments, and announcements.
- Password hashing, session authentication, and CSRF protection.

## Technology

Java 8, Spring MVC, Hibernate, PostgreSQL, Maven, JSP/JSTL, Docker, and Tomcat 9.

## Deployment configuration

The Dockerfile builds the WAR with Maven and runs it on Tomcat. Configure these environment variables on the hosting service:

| Variable | Purpose |
| --- | --- |
| `DB_URL` | PostgreSQL JDBC URL, for example `jdbc:postgresql://host:5432/database` |
| `DB_USERNAME` | Database username |
| `DB_PASSWORD` | Database password |
| `DB_INITIALIZE` | Set to `true` to create missing tables and add sample data |
| `ADMIN_INITIAL_PASSWORD` | Initial administrator password |
| `PORT` | Set to `8080` for the supplied Tomcat image on Render |

The initializer is intended for a new database. It adds sample departments and courses and runs when the application starts while `DB_INITIALIZE=true`. Disable it after initial setup to avoid restoring deleted sample entries. The initial administrator is created only when the administrators table is empty. Remove `ADMIN_INITIAL_PASSWORD` from the environment after the account is created and use the portal to change the password.

Keep credentials out of the repository. Database schema initialization does not migrate existing MySQL data.

## Local build

Install JDK 8 or later, Maven, and PostgreSQL. Create a PostgreSQL database and configure the variables above, then run:

```bash
mvn clean package
```

Deploy `target/student-registration.war` to Tomcat 9. The original MySQL setup and Eclipse instructions are available on the [main branch](https://github.com/chnvsteja/online-student-registration-system).
