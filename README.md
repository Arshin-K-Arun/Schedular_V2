# SpringSecureApp

A Spring Boot + Thymeleaf web application demonstrating a full basic setup:

- Form-based **authentication** (Spring Security, BCrypt password hashing)
- Role-based **authorization** (`USER`, `ADMIN`)
- Shared **header**, **footer** and **side menu** Thymeleaf fragments
- Public **landing page**, login, registration, dashboard, profile and admin pages
- H2 in-memory database with JPA, seeded with demo accounts

## Requirements

- Java 8+
- Maven 3.6+

## Run

```bash
mvn spring-boot:run
```

The app starts on http://localhost:8080

## Demo accounts

| Username | Password  | Roles       |
|----------|-----------|-------------|
| admin    | Admin@123 | USER, ADMIN |
| user     | User@123  | USER        |

## Pages

- `/` - public landing page
- `/login` - sign in
- `/register` - create a new account (USER role)
- `/dashboard` - authenticated area (USER, ADMIN)
- `/profile` - current user's profile and roles
- `/admin` - user management, restricted to ADMIN
- `/h2-console` - H2 database console (dev only)

## Project structure

```
src/main/java/com/example/demo
├── config          # SecurityConfig, DataInitializer
├── controller       # Home, Login, Registration, Dashboard, Admin controllers
├── model            # User, Role JPA entities
├── repository       # Spring Data JPA repositories
└── service          # UserDetailsService, UserPrincipal, UserService

src/main/resources
├── templates
│   ├── fragments     # header.html, footer.html, sidemenu.html
│   └── *.html        # index, login, register, dashboard, profile, admin, access-denied
└── static/css/style.css
```
