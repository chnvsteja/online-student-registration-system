package com.college.registration.dao;

/** Search criteria for the administrator student list and CSV export. */
public class StudentFilter {

    private String q;
    private Long departmentId;
    private String program;
    /** null = any, TRUE = active only, FALSE = inactive only. */
    private Boolean active;

    public String getQ() { return q; }
    public void setQ(String q) { this.q = q; }
    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
    public String getProgram() { return program; }
    public void setProgram(String program) { this.program = program; }
    public Boolean getActive() { return active; }
    public void setActive(Boolean active) { this.active = active; }
}
