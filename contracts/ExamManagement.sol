// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ExamManagement {

    enum Role { None, Student, Teacher }
    enum ExamStatus { Open, Closed }

    struct User {
        Role role;
        bool registered;
    }

    struct Exam {
        uint examId;
        string subject;
        address teacher;
        ExamStatus status;
        mapping(address => bool) hasSubmitted;
        mapping(address => string) answers;
        mapping(address => int) grades;
    }

    mapping(address => User) public users;
    mapping(uint => Exam) private exams;
    uint public examCount;

    event UserRegistered(address user, Role role);
    event ExamCreated(uint examId, string subject, address teacher);
    event AnswerSubmitted(uint examId, address student);
    event GradeAssigned(uint examId, address student, int grade);

    modifier onlyTeacher() {
        require(users[msg.sender].role == Role.Teacher, "Only teachers allowed");
        _;
    }

    modifier onlyStudent() {
        require(users[msg.sender].role == Role.Student, "Only students allowed");
        _;
    }

    modifier examExists(uint examId) {
        require(examId < examCount, "Exam does not exist");
        _;
    }

    // Register a user as Student or Teacher
    function registerUser(Role role) public {
        require(!users[msg.sender].registered, "Already registered");
        require(role == Role.Student || role == Role.Teacher, "Invalid role");

        users[msg.sender] = User(role, true);

        emit UserRegistered(msg.sender, role);
    }

    // Teacher creates an exam
    function createExam(string memory subject) public onlyTeacher {
        Exam storage e = exams[examCount];
        e.examId = examCount;
        e.subject = subject;
        e.teacher = msg.sender;
        e.status = ExamStatus.Open;

        emit ExamCreated(examCount, subject, msg.sender);

        examCount++;
    }

    // Student submits answers
    function submitAnswer(uint examId, string memory answer)
        public
        onlyStudent
        examExists(examId)
    {
        Exam storage e = exams[examId];

        require(e.status == ExamStatus.Open, "Exam closed");
        require(!e.hasSubmitted[msg.sender], "Already submitted (anti-cheat)");

        e.answers[msg.sender] = answer;
        e.hasSubmitted[msg.sender] = true;

        emit AnswerSubmitted(examId, msg.sender);
    }

    // Teacher assigns grade
    function assignGrade(uint examId, address student, int grade)
        public
        onlyTeacher
        examExists(examId)
    {
        Exam storage e = exams[examId];

        require(e.teacher == msg.sender, "Not your exam");
        require(e.hasSubmitted[student], "Student didn't submit");

        e.grades[student] = grade;

        emit GradeAssigned(examId, student, grade);
    }

    // Close exam to prevent new submissions
    function closeExam(uint examId)
        public
        onlyTeacher
        examExists(examId)
    {
        Exam storage e = exams[examId];
        require(e.teacher == msg.sender, "Not your exam");
        e.status = ExamStatus.Closed;
    }

    // View student answers (only by teacher)
    function getAnswer(uint examId, address student)
        public
        view
        onlyTeacher
        returns (string memory)
    {
        Exam storage e = exams[examId];
        return e.answers[student];
    }

    // View grade
    function getGrade(uint examId, address student)
        public
        view
        returns (int)
    {
        Exam storage e = exams[examId];
        return e.grades[student];
    }
}
