package com.college.registration.config;

import java.util.Properties;

import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;
import org.springframework.orm.hibernate5.HibernateTransactionManager;
import org.springframework.orm.hibernate5.LocalSessionFactoryBean;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.EnableTransactionManagement;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

/**
 * Application services: data source, Hibernate, transactions and password hashing.
 * Credentials are read from db.properties (see that file); nothing sensitive is hard-coded.
 */
@Configuration
@EnableTransactionManagement
@PropertySource({"classpath:db.properties", "classpath:application.properties"})
@ComponentScan(basePackages = {
        "com.college.registration.dao",
        "com.college.registration.service",
        "com.college.registration.interceptor"})
public class AppConfig {

    @Autowired
    private Environment env;

    @Bean(destroyMethod = "close")
    public HikariDataSource dataSource() {
        HikariConfig cfg = new HikariConfig();
        cfg.setPoolName("studentRegistrationPool");
        cfg.setJdbcUrl(env.getRequiredProperty("db.url"));
        cfg.setUsername(env.getRequiredProperty("db.username"));
        cfg.setPassword(env.getProperty("db.password", ""));
        cfg.setDriverClassName(env.getProperty("db.driver", "org.postgresql.Driver"));
        cfg.setMaximumPoolSize(Integer.parseInt(env.getProperty("db.pool.size", "10")));
        HikariDataSource dataSource = new HikariDataSource(cfg);
        if (Boolean.parseBoolean(env.getProperty("db.initialize", "false"))) {
            new ResourceDatabasePopulator(new ClassPathResource("postgresql-setup.sql")).execute(dataSource);
        }
        return dataSource;
    }

    @Bean
    public LocalSessionFactoryBean sessionFactory(HikariDataSource dataSource) {
        LocalSessionFactoryBean factory = new LocalSessionFactoryBean();
        factory.setDataSource(dataSource);
        factory.setPackagesToScan("com.college.registration.entity");
        Properties props = new Properties();
        props.setProperty("hibernate.dialect", env.getProperty("hibernate.dialect", "org.hibernate.dialect.PostgreSQL10Dialect"));
        props.setProperty("hibernate.show_sql", env.getProperty("hibernate.show_sql", "false"));
        props.setProperty("hibernate.format_sql", env.getProperty("hibernate.format_sql", "false"));
        // Deliberately NO hibernate.hbm2ddl.auto: the schema is created only by database/setup.sql.
        factory.setHibernateProperties(props);
        return factory;
    }

    @Bean
    public HibernateTransactionManager transactionManager(SessionFactory sessionFactory) {
        return new HibernateTransactionManager(sessionFactory);
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder(10);
    }
}
