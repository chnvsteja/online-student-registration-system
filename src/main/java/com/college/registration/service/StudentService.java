package com.college.registration.service;

import java.util.Arrays;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.college.registration.dao.DepartmentDao;
import com.college.registration.dao.StudentDao;
import com.college.registration.dao.StudentFilter;
import com.college.registration.entity.Department;
import com.college.registration.entity.Student;
import com.college.registration.util.BusinessException;
import com.college.registration.util.DateUtil;
import com.college.registration.util.ExceptionUtil;
import com.college.registration.util.PageResult;
import com.college.registration.util.ValidationUtil;

@Service
@Transactional
public class StudentService {

    public static final List<String> GENDERS = Arrays.asList("Male", "Female", "Other");
    public static final int MAX_SEMESTER = 12;

    @Autowired
    private StudentDao studentDao;
    @Autowired
    private DepartmentDao departmentDao;
    @Autowired
    private PasswordEncoder encoder;
    @Autowired
    private LoginAttemptService attempts;
    @Autowired
    private Environment env;

    private volatile String dummyHash;

    private String dummy() {
        if (dummyHash == null) {
            dummyHash = encoder.encode("timing-equaliser-2");
        }
        return dummyHash;
    }

    // ------------------------------------------------------------------ registration

    @Transactional(readOnly = true)
    public Map<String, String> validateRegistration(Map<String, String> f, String password, String confirm) {
        Map<String, String> e = validatePersonal(f);
        String email = f.get("email");
        if (ValidationUtil.isBlank(email)) {
            e.put("email", "Email address is required.");
        } else if (!ValidationUtil.isEmail(email)) {
            e.put("email", "Enter a valid email address.");
        } else if (studentDao.emailTaken(email, null)) {
            e.put("email", "This email address is already registered.");
        }
        validateAcademic(f, e, true);
        if (ValidationUtil.isBlank(password)) {
            e.put("password", "Password is required.");
        } else if (!ValidationUtil.isStrongPassword(password)) {
            e.put("password", "Password must be 8-72 characters and include letters and digits.");
        }
        if (ValidationUtil.isBlank(confirm)) {
            e.put("confirmPassword", "Please confirm your password.");
        } else if (!confirm.equals(password)) {
            e.put("confirmPassword", "Passwords do not match.");
        }
        return e;
    }

    /** Creates the account; call validateRegistration first. The registration number is generated. */
    public Student register(Map<String, String> f, String password) {
        Student s = new Student();
        applyPersonal(s, f);
        s.setEmail(f.get("email").trim().toLowerCase());
        applyAcademic(s, f);
        s.setAcademicYear(DateUtil.currentAcademicYear());
        s.setPasswordHash(encoder.encode(password));
        s.setActive(true);
        // Temporary unique value; replaced by the generated number once the id is known.
        s.setRegistrationNumber("TMP" + UUID.randomUUID().toString().replace("-", "").substring(0, 20));
        try {
            studentDao.save(s);
            studentDao.flush();
            String prefix = env.getProperty("college.regPrefix", "REG").trim().toUpperCase();
            int year = java.time.LocalDate.now().getYear();
            s.setRegistrationNumber(String.format("%s%d%05d", prefix, year, s.getId()));
            studentDao.flush();
        } catch (RuntimeException ex) {
            if (ExceptionUtil.isConstraintViolation(ex)) {
                throw new BusinessException("An account with this email address already exists.");
            }
            throw ex;
        }
        return s;
    }

    // ------------------------------------------------------------------ authentication

    public Student authenticate(String identifier, String password, String clientAddress) {
        String id = identifier == null ? "" : identifier.trim();
        String key = "student:" + clientAddress + ":" + id.toLowerCase();
        attempts.checkAllowed(key);
        Student s = id.isEmpty() ? null : studentDao.findByLogin(id);
        boolean matches = encoder.matches(password == null ? "" : password,
                s != null && !ValidationUtil.isBlank(s.getPasswordHash()) ? s.getPasswordHash() : dummy());
        if (s == null || !matches) {
            attempts.recordFailure(key);
            throw new BusinessException("Invalid email / registration number or password.");
        }
        if (!s.isActive()) {
            throw new BusinessException("Your account has been deactivated. Please contact the administration office.");
        }
        attempts.recordSuccess(key);
        return s;
    }

    @Transactional(readOnly = true)
    public boolean isActive(Long id) {
        Student s = studentDao.findById(id);
        return s != null && s.isActive();
    }

    // ------------------------------------------------------------------ student self-service

    @Transactional(readOnly = true)
    public Student get(Long id) {
        return studentDao.findById(id);
    }

    /** Students may change only personal contact details; academic data and status are admin-controlled. */
    public Map<String, String> updateOwnProfile(Long id, Map<String, String> f) {
        Map<String, String> errors = validatePersonal(f);
        if (errors.isEmpty()) {
            Student s = studentDao.findById(id);
            if (s == null) {
                throw new BusinessException("Student not found.");
            }
            applyPersonal(s, f);
        }
        return errors;
    }

    public Map<String, String> changePassword(Long id, String current, String newPassword, String confirm) {
        Map<String, String> errors = new LinkedHashMap<String, String>();
        Student s = studentDao.findById(id);
        if (s == null) {
            throw new BusinessException("Student not found.");
        }
        if (ValidationUtil.isBlank(current) || ValidationUtil.isBlank(s.getPasswordHash())
                || !encoder.matches(current, s.getPasswordHash())) {
            errors.put("currentPassword", "Current password is incorrect.");
        }
        if (!ValidationUtil.isStrongPassword(newPassword)) {
            errors.put("newPassword", "New password must be 8-72 characters and include letters and digits.");
        } else if (newPassword.equals(current)) {
            errors.put("newPassword", "New password must be different from the current password.");
        }
        if (newPassword == null || !newPassword.equals(confirm)) {
            errors.put("confirmPassword", "Passwords do not match.");
        }
        if (errors.isEmpty()) {
            s.setPasswordHash(encoder.encode(newPassword));
        }
        return errors;
    }

    // ------------------------------------------------------------------ administration

    @Transactional(readOnly = true)
    public PageResult<Student> search(StudentFilter filter, int page, int size) {
        return studentDao.search(filter, page, size);
    }

    @Transactional(readOnly = true)
    public List<Student> listForExport(StudentFilter filter) {
        return studentDao.searchAll(filter);
    }

    @Transactional(readOnly = true)
    public List<Student> byDepartment(Long departmentId) {
        return studentDao.findByDepartment(departmentId);
    }

    @Transactional(readOnly = true)
    public Map<String, String> validateAdminEdit(Long id, Map<String, String> f) {
        Map<String, String> e = validatePersonal(f);
        String email = f.get("email");
        if (ValidationUtil.isBlank(email)) {
            e.put("email", "Email address is required.");
        } else if (!ValidationUtil.isEmail(email)) {
            e.put("email", "Enter a valid email address.");
        } else if (studentDao.emailTaken(email, id)) {
            e.put("email", "This email address belongs to another student.");
        }
        validateAcademic(f, e, false);
        if (!ValidationUtil.isAcademicYear(f.get("academicYear"))) {
            e.put("academicYear", "Use the format 2026-27.");
        }
        return e;
    }

    public void adminUpdate(Long id, Map<String, String> f) {
        Student s = studentDao.findById(id);
        if (s == null) {
            throw new BusinessException("Student not found.");
        }
        applyPersonal(s, f);
        s.setEmail(f.get("email").trim().toLowerCase());
        applyAcademic(s, f);
        s.setAcademicYear(f.get("academicYear").trim());
        try {
            studentDao.flush();
        } catch (RuntimeException ex) {
            if (ExceptionUtil.isConstraintViolation(ex)) {
                throw new BusinessException("This email address belongs to another student.");
            }
            throw ex;
        }
    }

    /** Soft deactivation: the record and its history are always kept. */
    public void setActive(Long id, boolean active) {
        Student s = studentDao.findById(id);
        if (s == null) {
            throw new BusinessException("Student not found.");
        }
        s.setActive(active);
    }

    /** Lets an administrator set a new password (e.g. for imported students without one). */
    public void adminResetPassword(Long id, String newPassword) {
        if (!ValidationUtil.isStrongPassword(newPassword)) {
            throw new BusinessException("Password must be 8-72 characters and include letters and digits.");
        }
        Student s = studentDao.findById(id);
        if (s == null) {
            throw new BusinessException("Student not found.");
        }
        s.setPasswordHash(encoder.encode(newPassword));
    }

    // ------------------------------------------------------------------ shared validation / mapping

    private Map<String, String> validatePersonal(Map<String, String> f) {
        Map<String, String> e = new LinkedHashMap<String, String>();
        if (!ValidationUtil.isPersonName(f.get("firstName"))) {
            e.put("firstName", "Enter a valid first name (letters only, up to 60 characters).");
        }
        if (!ValidationUtil.isPersonName(f.get("lastName"))) {
            e.put("lastName", "Enter a valid last name (letters only, up to 60 characters).");
        }
        String phone = f.get("phone");
        if (ValidationUtil.isBlank(phone)) {
            e.put("phone", "Phone number is required.");
        } else if (!ValidationUtil.isPhone(phone)) {
            e.put("phone", "Enter a valid phone number (10-13 digits, optional leading +).");
        }
        if (!GENDERS.contains(f.get("gender"))) {
            e.put("gender", "Please select a gender.");
        }
        Date dob = DateUtil.parse(f.get("dateOfBirth"));
        if (ValidationUtil.isBlank(f.get("dateOfBirth"))) {
            e.put("dateOfBirth", "Date of birth is required.");
        } else if (dob == null) {
            e.put("dateOfBirth", "Enter a valid date.");
        } else if (!dob.before(DateUtil.today()) || dob.before(DateUtil.parse("1940-01-01"))) {
            e.put("dateOfBirth", "Date of birth must be a past date after 1940.");
        }
        String address = f.get("address");
        if (ValidationUtil.isBlank(address)) {
            e.put("address", "Address is required.");
        } else if (address.trim().length() > 500) {
            e.put("address", "Address must not exceed 500 characters.");
        }
        return e;
    }

    private void validateAcademic(Map<String, String> f, Map<String, String> e, boolean requireActiveDepartment) {
        Long deptId = ValidationUtil.toLong(f.get("departmentId"));
        Department d = deptId == null ? null : departmentDao.findById(deptId);
        if (d == null) {
            e.put("departmentId", "Please select a department.");
        } else if (requireActiveDepartment && !d.isActive()) {
            e.put("departmentId", "This department is not accepting registrations.");
        }
        String program = f.get("program");
        if (ValidationUtil.isBlank(program)) {
            e.put("program", "Course / specialization is required.");
        } else if (program.trim().length() > 120) {
            e.put("program", "Course / specialization must not exceed 120 characters.");
        }
        int sem = ValidationUtil.toInt(f.get("currentSemester"), -1);
        if (sem < 1 || sem > MAX_SEMESTER) {
            e.put("currentSemester", "Select a semester between 1 and " + MAX_SEMESTER + ".");
        }
    }

    private void applyPersonal(Student s, Map<String, String> f) {
        s.setFirstName(f.get("firstName").trim());
        s.setLastName(f.get("lastName").trim());
        s.setPhone(f.get("phone").trim());
        s.setGender(f.get("gender"));
        s.setDateOfBirth(DateUtil.parse(f.get("dateOfBirth")));
        s.setAddress(f.get("address").trim());
    }

    private void applyAcademic(Student s, Map<String, String> f) {
        s.setDepartment(departmentDao.findById(ValidationUtil.toLong(f.get("departmentId"))));
        s.setProgram(f.get("program").trim());
        s.setCurrentSemester(ValidationUtil.toInt(f.get("currentSemester"), 1));
    }
}
