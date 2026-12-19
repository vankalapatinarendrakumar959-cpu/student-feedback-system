(function () {
    'use strict';

    const STORAGE_KEY = 'sfs_demo_state_v1';

    const COURSES = [
        'B.Tech Computer Science',
        'B.Tech Information Technology',
        'B.Tech Electronics & Comm',
        'Master of Computer Applications (MCA)',
        'B.Sc Computer Science',
        'Business Administration (MBA)'
    ];

    function defaultState() {
        return {
            students: [
                {
                    id: 1,
                    rollNo: '2026CS101',
                    name: 'Rahul Sharma',
                    email: 'rahul.sharma@feedback.edu',
                    course: 'B.Tech Computer Science',
                    password: 'password123'
                },
                {
                    id: 2,
                    rollNo: '2026IT102',
                    name: 'Priya Patel',
                    email: 'priya.patel@feedback.edu',
                    course: 'B.Tech Information Technology',
                    password: 'password123'
                },
                {
                    id: 3,
                    rollNo: '2026EC103',
                    name: 'Aman Verma',
                    email: 'aman.verma@feedback.edu',
                    course: 'B.Tech Electronics & Comm',
                    password: 'password123'
                }
            ],
            admins: [
                {
                    id: 1,
                    username: 'admin',
                    password: 'admin123',
                    fullName: 'System Administrator',
                    email: 'admin@feedback.edu'
                }
            ],
            feedbacks: [
                {
                    id: 1,
                    studentId: 1,
                    studentName: 'Rahul Sharma',
                    rollNo: '2026CS101',
                    course: 'B.Tech Computer Science',
                    subject: 'Data Structures & Algorithms',
                    rating: 5,
                    feedbackText: 'The practical lab sessions and explanations of dynamic programming concepts were very clear.',
                    submittedAt: '2026-10-28 14:30:00'
                },
                {
                    id: 2,
                    studentId: 2,
                    studentName: 'Priya Patel',
                    rollNo: '2026IT102',
                    course: 'B.Tech Information Technology',
                    subject: 'Database Management Systems',
                    rating: 4,
                    feedbackText: 'Helpful lectures on normalization and indexing. Would appreciate more hands-on NoSQL lab work.',
                    submittedAt: '2026-10-29 09:15:00'
                },
                {
                    id: 3,
                    studentId: 3,
                    studentName: 'Aman Verma',
                    rollNo: '2026EC103',
                    course: 'B.Tech Electronics & Comm',
                    subject: 'Signals and Systems',
                    rating: 3,
                    feedbackText: 'Course content is well structured, though the pacing of Fourier Transform problems was a bit fast.',
                    submittedAt: '2026-10-29 11:45:00'
                }
            ],
            nextStudentId: 4,
            nextFeedbackId: 4,
            currentStudentRollNo: null,
            currentAdminUsername: null
        };
    }

    function loadState() {
        try {
            const raw = localStorage.getItem(STORAGE_KEY);
            if (!raw) return defaultState();
            const parsed = JSON.parse(raw);
            if (!parsed || !Array.isArray(parsed.students) || !Array.isArray(parsed.feedbacks)) {
                return defaultState();
            }
            return parsed;
        } catch (err) {
            return defaultState();
        }
    }

    function saveState() {
        try {
            localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
        } catch (err) {
            // ignore quota errors
        }
    }

    let state = loadState();
    let flash = null; // { type: 'success'|'danger'|'info', text: '' }
    let lastSubmitted = null;
    let adminCourseFilter = 'ALL';
    let adminSearchQuery = '';

    function esc(value) {
        return String(value == null ? '' : value)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#x27;');
    }

    function getCurrentStudent() {
        if (!state.currentStudentRollNo) return null;
        return state.students.find(function (s) {
            return s.rollNo.toUpperCase() === state.currentStudentRollNo.toUpperCase();
        }) || null;
    }

    function getCurrentAdmin() {
        if (!state.currentAdminUsername) return null;
        return state.admins.find(function (a) {
            return a.username === state.currentAdminUsername;
        }) || null;
    }

    function formatNow() {
        const d = new Date();
        const pad = function (n) { return String(n).padStart(2, '0'); };
        return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()) +
            ' ' + pad(d.getHours()) + ':' + pad(d.getMinutes()) + ':' + pad(d.getSeconds());
    }

    function stars(count) {
        let out = '';
        for (let i = 0; i < count; i++) out += '&#9733;';
        return out;
    }

    function consumeFlashHtml() {
        if (!flash) return '';
        const html = '<div class="alert alert-' + esc(flash.type) + '"><span>' + esc(flash.text) + '</span></div>';
        flash = null;
        return html;
    }

    function navigate(route) {
        if (window.location.hash === '#' + route) {
            render();
        } else {
            window.location.hash = route;
        }
    }

    function renderNavbar() {
        const navbar = document.getElementById('navbar');
        const student = getCurrentStudent();
        const admin = getCurrentAdmin();

        let brandIconStyle = '';
        let brandSuffix = '';
        let links = '';

        if (student) {
            links =
                '<li><span class="user-tag">' + esc(student.name) + ' (' + esc(student.rollNo) + ')</span></li>' +
                '<li><a href="#/feedback" class="nav-link">Submit Feedback</a></li>' +
                '<li><a href="#/my-feedback" class="nav-link">My Submissions</a></li>' +
                '<li><button type="button" class="btn btn-danger btn-sm" id="logoutBtn">Logout</button></li>';
        } else if (admin) {
            brandIconStyle = ' style="background:#b45309;"';
            brandSuffix = ' <small style="font-size:0.75rem; color:#b45309; font-weight:700;">[ADMIN]</small>';
            links =
                '<li><span class="user-tag" style="background:#fef3c7; color:#b45309;">Admin: ' + esc(admin.username) + ' (' + esc(admin.fullName) + ')</span></li>' +
                '<li><a href="#/admin-dashboard" class="nav-link">Dashboard</a></li>' +
                '<li><button type="button" class="btn btn-danger btn-sm" id="logoutBtn">Logout</button></li>';
        } else {
            links =
                '<li><a href="#/student-login" class="nav-link">Student Login</a></li>' +
                '<li><a href="#/admin-login" class="nav-link">Admin Login</a></li>';
        }

        navbar.innerHTML =
            '<a href="#/" class="nav-brand">' +
                '<div class="nav-brand-icon"' + brandIconStyle + '>SF</div>' +
                '<span>FeedbackPortal' + brandSuffix + '</span>' +
            '</a>' +
            '<nav><ul class="nav-links">' + links + '</ul></nav>';

        const logoutBtn = document.getElementById('logoutBtn');
        if (logoutBtn) {
            logoutBtn.addEventListener('click', function () {
                state.currentStudentRollNo = null;
                state.currentAdminUsername = null;
                saveState();
                flash = { type: 'success', text: 'You have been logged out.' };
                navigate('/');
            });
        }
    }

    function renderHome(app) {
        const student = getCurrentStudent();
        const admin = getCurrentAdmin();

        const studentCta = student
            ? '<a href="#/feedback" class="btn btn-primary btn-block">Go to Feedback Form &rarr;</a>'
            : '<div style="display:flex; gap:0.75rem;">' +
                '<a href="#/student-login" class="btn btn-primary" style="flex:1;">Student Login</a>' +
                '<a href="#/student-register" class="btn btn-outline" style="flex:1;">Register</a>' +
              '</div>';

        const adminCta = admin
            ? '<a href="#/admin-dashboard" class="btn btn-primary btn-block">Open Admin Dashboard &rarr;</a>'
            : '<a href="#/admin-login" class="btn btn-outline btn-block">Admin Login &rarr;</a>';

        app.innerHTML =
            consumeFlashHtml() +
            '<section class="hero">' +
                '<h1>Student Feedback Management System</h1>' +
                '<p>A Java + JSP + JDBC web application built with MVC architecture for collecting student feedback on courses and subjects.</p>' +
            '</section>' +
            '<section class="portal-grid">' +
                '<div class="card">' +
                    '<div class="card-icon icon-student">S</div>' +
                    '<h2>Student Portal</h2>' +
                    '<p>Log in with your roll number to submit feedback, rate subjects from 1 to 5 stars, and review your previous submissions.</p>' +
                    studentCta +
                '</div>' +
                '<div class="card">' +
                    '<div class="card-icon icon-admin">A</div>' +
                    '<h2>Admin Portal</h2>' +
                    '<p>Sign in as administrator to view all submitted feedback, filter by course, search entries, delete records, and export CSV reports.</p>' +
                    adminCta +
                '</div>' +
            '</section>' +
            '<section style="margin-top:3.5rem;">' +
                '<h3 style="text-align:center; margin-bottom:1.5rem; color:var(--dark); font-size:1.25rem;">Core Components</h3>' +
                '<div class="stats-grid">' +
                    '<div class="stat-card"><div class="stat-icon" style="background:#e0e7ff; color:#4338ca;">MVC</div><div class="stat-info"><h3>MVC Design</h3><p>Beans &amp; DAOs (Model), JSPs (View), Servlets (Controller)</p></div></div>' +
                    '<div class="stat-card"><div class="stat-icon" style="background:#dcfce7; color:#15803d;">SQL</div><div class="stat-info"><h3>JDBC Queries</h3><p>MySQL access via PreparedStatement parameters</p></div></div>' +
                    '<div class="stat-card"><div class="stat-icon" style="background:#fef9c3; color:#a16207;">SID</div><div class="stat-info"><h3>Sessions</h3><p>HttpSession login tracking, filter guard, and logout</p></div></div>' +
                '</div>' +
            '</section>';
    }

    function renderStudentLogin(app) {
        if (getCurrentStudent()) {
            navigate('/feedback');
            return;
        }
        app.innerHTML =
            '<div class="auth-wrapper"><div class="card">' +
                '<div style="text-align:center; margin-bottom:1.5rem;">' +
                    '<div class="card-icon icon-student" style="margin:0 auto 0.75rem;">S</div>' +
                    '<h2>Student Login</h2>' +
                    '<p>Enter your roll number and password to continue</p>' +
                '</div>' +
                consumeFlashHtml() +
                '<div id="formError"></div>' +
                '<form id="studentLoginForm">' +
                    '<div class="form-group">' +
                        '<label for="rollNo" class="form-label">Student Roll Number <span class="required">*</span></label>' +
                        '<input type="text" id="rollNo" name="rollNo" class="form-control" placeholder="e.g. 2026CS101" required>' +
                    '</div>' +
                    '<div class="form-group">' +
                        '<label for="password" class="form-label">Password <span class="required">*</span></label>' +
                        '<input type="password" id="password" name="password" class="form-control" placeholder="Enter your password" required>' +
                    '</div>' +
                    '<div style="margin-top:1.5rem;"><button type="submit" class="btn btn-primary btn-block">Log In &rarr;</button></div>' +
                '</form>' +
                '<div style="margin-top:1.5rem; text-align:center; font-size:0.9rem; color:var(--text-secondary);">' +
                    'Don\'t have an account? <a href="#/student-register" style="color:var(--primary); font-weight:600; text-decoration:none;">Register here</a>' +
                '</div>' +
                '<div class="alert alert-info" style="margin-top:1.5rem; font-size:0.82rem;">' +
                    '<div><strong>Demo Student:</strong><br>Roll No: <code>2026CS101</code> | Password: <code>password123</code></div>' +
                '</div>' +
            '</div></div>';

        document.getElementById('studentLoginForm').addEventListener('submit', function (e) {
            e.preventDefault();
            const rollNo = document.getElementById('rollNo').value.trim().toUpperCase();
            const password = document.getElementById('password').value;
            const found = state.students.find(function (s) {
                return s.rollNo.toUpperCase() === rollNo && s.password === password;
            });
            if (!found) {
                document.getElementById('formError').innerHTML =
                    '<div class="alert alert-danger"><span>Invalid Roll Number or Password. Please try again.</span></div>';
                return;
            }
            state.currentAdminUsername = null;
            state.currentStudentRollNo = found.rollNo;
            saveState();
            navigate('/feedback');
        });
    }

    function renderStudentRegister(app) {
        const courseOptions = COURSES.map(function (c) {
            return '<option value="' + esc(c) + '">' + esc(c) + '</option>';
        }).join('');

        app.innerHTML =
            '<div class="auth-wrapper" style="max-width:540px;"><div class="card">' +
                '<div style="text-align:center; margin-bottom:1.5rem;">' +
                    '<div class="card-icon icon-student" style="margin:0 auto 0.75rem;">+</div>' +
                    '<h2>Create Student Account</h2>' +
                    '<p>Register to submit course feedback</p>' +
                '</div>' +
                '<div id="formError"></div>' +
                '<form id="registerForm">' +
                    '<div class="form-group"><label for="name" class="form-label">Full Name <span class="required">*</span></label><input type="text" id="name" class="form-control" placeholder="e.g. Ananya Rao" required></div>' +
                    '<div class="form-group"><label for="rollNo" class="form-label">Roll Number <span class="required">*</span></label><input type="text" id="rollNo" class="form-control" placeholder="e.g. 2026CS201" required></div>' +
                    '<div class="form-group"><label for="email" class="form-label">Email Address <span class="required">*</span></label><input type="email" id="email" class="form-control" placeholder="e.g. ananya@college.edu" required></div>' +
                    '<div class="form-group"><label for="course" class="form-label">Enrolled Course <span class="required">*</span></label><select id="course" class="form-control" required><option value="">-- Select Your Course --</option>' + courseOptions + '</select></div>' +
                    '<div class="form-group"><label for="password" class="form-label">Password <span class="required">*</span></label><input type="password" id="password" class="form-control" placeholder="Minimum 6 characters" required></div>' +
                    '<div class="form-group"><label for="confirmPassword" class="form-label">Confirm Password <span class="required">*</span></label><input type="password" id="confirmPassword" class="form-control" placeholder="Re-enter password" required></div>' +
                    '<div style="margin-top:1.5rem;"><button type="submit" class="btn btn-primary btn-block">Register Account &rarr;</button></div>' +
                '</form>' +
                '<div style="margin-top:1.5rem; text-align:center; font-size:0.9rem; color:var(--text-secondary);">' +
                    'Already registered? <a href="#/student-login" style="color:var(--primary); font-weight:600; text-decoration:none;">Sign in here</a>' +
                '</div>' +
            '</div></div>';

        document.getElementById('registerForm').addEventListener('submit', function (e) {
            e.preventDefault();
            const name = document.getElementById('name').value.trim();
            const rollNo = document.getElementById('rollNo').value.trim().toUpperCase();
            const email = document.getElementById('email').value.trim();
            const course = document.getElementById('course').value.trim();
            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            const errs = [];

            if (!name || !rollNo || !email || !course) errs.push('All fields are required.');
            if (password.length < 6) errs.push('Password must be at least 6 characters.');
            else if (password !== confirmPassword) errs.push('Passwords do not match.');
            if (state.students.some(function (s) { return s.rollNo.toUpperCase() === rollNo; })) {
                errs.push('Roll Number is already registered.');
            }
            if (state.students.some(function (s) { return s.email.toLowerCase() === email.toLowerCase(); })) {
                errs.push('Email address is already registered.');
            }

            if (errs.length) {
                document.getElementById('formError').innerHTML =
                    '<div class="alert alert-danger"><span>' + esc(errs.join(' ')) + '</span></div>';
                return;
            }

            const student = {
                id: state.nextStudentId++,
                rollNo: rollNo,
                name: name,
                email: email,
                course: course,
                password: password
            };
            state.students.push(student);
            state.currentAdminUsername = null;
            state.currentStudentRollNo = student.rollNo;
            saveState();
            flash = { type: 'success', text: 'Welcome, ' + student.name + '. Your account has been registered.' };
            navigate('/feedback');
        });
    }

    function renderFeedbackForm(app) {
        const student = getCurrentStudent();
        if (!student) {
            flash = { type: 'danger', text: 'Please log in with your student account first.' };
            navigate('/student-login');
            return;
        }

        app.innerHTML =
            consumeFlashHtml() +
            '<div id="formError"></div>' +
            '<div style="max-width:720px; margin:1.5rem auto;"><div class="card">' +
                '<div style="border-bottom:1px solid var(--border); padding-bottom:1rem; margin-bottom:1.5rem;">' +
                    '<h2>Student Feedback Form</h2>' +
                    '<p style="margin-bottom:0;">Share feedback about your course, subject, or faculty.</p>' +
                '</div>' +
                '<form id="feedbackForm">' +
                    '<div style="display:grid; grid-template-columns:1fr 1fr; gap:1rem;">' +
                        '<div class="form-group"><label class="form-label">Student Name</label><input type="text" class="form-control" value="' + esc(student.name) + '" readonly></div>' +
                        '<div class="form-group"><label class="form-label">Roll Number</label><input type="text" class="form-control" value="' + esc(student.rollNo) + '" readonly></div>' +
                    '</div>' +
                    '<div class="form-group"><label class="form-label">Enrolled Course</label><input type="text" class="form-control" value="' + esc(student.course) + '" readonly></div>' +
                    '<div class="form-group"><label for="subject" class="form-label">Subject / Module / Faculty <span class="required">*</span></label><input type="text" id="subject" class="form-control" placeholder="e.g. Data Structures, Database Systems" required></div>' +
                    '<div class="form-group">' +
                        '<label class="form-label">Rating Score <span class="required">*</span></label>' +
                        '<div class="rating-group">' +
                            '<input type="radio" id="star5" name="rating" value="5" checked><label for="star5" title="5 Stars - Excellent">&#9733;</label>' +
                            '<input type="radio" id="star4" name="rating" value="4"><label for="star4" title="4 Stars - Very Good">&#9733;</label>' +
                            '<input type="radio" id="star3" name="rating" value="3"><label for="star3" title="3 Stars - Good">&#9733;</label>' +
                            '<input type="radio" id="star2" name="rating" value="2"><label for="star2" title="2 Stars - Fair">&#9733;</label>' +
                            '<input type="radio" id="star1" name="rating" value="1"><label for="star1" title="1 Star - Poor">&#9733;</label>' +
                        '</div>' +
                        '<div class="form-hint">Click a star to rate (1 = Poor, 5 = Excellent)</div>' +
                    '</div>' +
                    '<div class="form-group">' +
                        '<label for="feedbackText" class="form-label">Detailed Feedback Comments <span class="required">*</span></label>' +
                        '<textarea id="feedbackText" class="form-control" placeholder="Describe what worked well and any suggestions for improvement..." required minlength="10"></textarea>' +
                        '<div style="display:flex; justify-content:space-between; font-size:0.8rem; color:var(--text-secondary); margin-top:0.35rem;">' +
                            '<span>Minimum 10 characters</span><span>Characters: <strong id="charCount">0</strong></span>' +
                        '</div>' +
                    '</div>' +
                    '<div style="margin-top:2rem; display:flex; gap:1rem;">' +
                        '<button type="submit" class="btn btn-primary" style="flex:2;">Submit Feedback &rarr;</button>' +
                        '<button type="reset" class="btn btn-outline" style="flex:1;">Reset</button>' +
                    '</div>' +
                '</form>' +
            '</div></div>';

        const textarea = document.getElementById('feedbackText');
        const counter = document.getElementById('charCount');
        const updateCount = function () {
            const len = textarea.value.length;
            counter.textContent = len;
            counter.style.color = len < 10 ? '#dc2626' : '#16a34a';
        };
        textarea.addEventListener('input', updateCount);

        const form = document.getElementById('feedbackForm');
        form.addEventListener('reset', function () {
            setTimeout(updateCount, 0);
        });
        form.addEventListener('submit', function (e) {
            e.preventDefault();
            const subject = document.getElementById('subject').value.trim();
            const ratingEl = form.querySelector('input[name="rating"]:checked');
            const rating = ratingEl ? parseInt(ratingEl.value, 10) : 0;
            const feedbackText = textarea.value.trim();

            if (!subject || rating < 1 || rating > 5 || feedbackText.length < 10) {
                document.getElementById('formError').innerHTML =
                    '<div class="alert alert-danger"><span>Please enter a subject, choose a rating, and write at least 10 characters of feedback.</span></div>';
                return;
            }

            const entry = {
                id: state.nextFeedbackId++,
                studentId: student.id,
                studentName: student.name,
                rollNo: student.rollNo,
                course: student.course,
                subject: subject,
                rating: rating,
                feedbackText: feedbackText,
                submittedAt: formatNow()
            };
            state.feedbacks.unshift(entry);
            lastSubmitted = entry;
            saveState();
            navigate('/feedback-success');
        });
    }

    function renderFeedbackSuccess(app) {
        const student = getCurrentStudent();
        if (!student) {
            navigate('/student-login');
            return;
        }
        const summary = lastSubmitted
            ? '<div style="background:#f8fafc; border:1px solid var(--border); border-radius:8px; padding:1.25rem; text-align:left; margin-bottom:2rem;">' +
                '<h4 style="margin-bottom:0.75rem; color:var(--dark);">Submission Summary</h4>' +
                '<div style="display:grid; grid-template-columns:140px 1fr; gap:0.5rem; font-size:0.9rem;">' +
                    '<span style="color:var(--text-secondary);">Roll Number:</span><strong>' + esc(lastSubmitted.rollNo) + '</strong>' +
                    '<span style="color:var(--text-secondary);">Course:</span><span>' + esc(lastSubmitted.course) + '</span>' +
                    '<span style="color:var(--text-secondary);">Subject / Topic:</span><span>' + esc(lastSubmitted.subject) + '</span>' +
                    '<span style="color:var(--text-secondary);">Rating:</span><span class="stars">' + stars(lastSubmitted.rating) + ' (' + lastSubmitted.rating + '/5)</span>' +
                    '<span style="color:var(--text-secondary);">Comments:</span><span style="white-space:pre-wrap; font-style:italic;">&ldquo;' + esc(lastSubmitted.feedbackText) + '&rdquo;</span>' +
                '</div>' +
              '</div>'
            : '';

        app.innerHTML =
            '<div style="max-width:650px; margin:2rem auto;"><div class="card" style="text-align:center;">' +
                '<div style="width:64px; height:64px; border-radius:50%; background:#dcfce7; color:#16a34a; font-size:2rem; display:flex; align-items:center; justify-content:center; margin:0 auto 1.25rem;">&#10003;</div>' +
                '<h2 style="color:var(--success); margin-bottom:0.5rem;">Feedback Submitted Successfully</h2>' +
                '<p style="color:var(--text-secondary); margin-bottom:1.5rem;">Thank you, <strong>' + esc(student.name) + '</strong>. Your feedback has been saved.</p>' +
                summary +
                '<div style="display:flex; gap:1rem; justify-content:center; flex-wrap:wrap;">' +
                    '<a href="#/feedback" class="btn btn-primary">Submit Another Feedback</a>' +
                    '<a href="#/my-feedback" class="btn btn-outline">View My Submissions</a>' +
                '</div>' +
            '</div></div>';
    }

    function renderMyFeedback(app) {
        const student = getCurrentStudent();
        if (!student) {
            navigate('/student-login');
            return;
        }
        const mine = state.feedbacks.filter(function (f) {
            return f.rollNo.toUpperCase() === student.rollNo.toUpperCase();
        });

        const rows = mine.length
            ? mine.map(function (f) {
                return '<tr>' +
                    '<td><strong>' + esc(f.subject) + '</strong></td>' +
                    '<td><span class="badge badge-course">' + esc(f.course) + '</span></td>' +
                    '<td><span class="stars">' + stars(f.rating) + '</span> <span class="badge badge-rating">' + f.rating + '/5</span></td>' +
                    '<td style="max-width:380px;">' + esc(f.feedbackText) + '</td>' +
                    '<td style="color:var(--text-secondary); font-size:0.85rem; white-space:nowrap;">' + esc(f.submittedAt) + '</td>' +
                '</tr>';
            }).join('')
            : '<tr><td colspan="5" style="text-align:center; padding:2.5rem; color:var(--text-secondary);">You have not submitted any feedback yet. <a href="#/feedback" style="color:var(--primary);">Submit your first feedback</a>.</td></tr>';

        app.innerHTML =
            '<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1.5rem; flex-wrap:wrap; gap:1rem;">' +
                '<div><h2>My Submitted Feedbacks</h2><p style="color:var(--text-secondary);">History of feedback you have submitted</p></div>' +
                '<a href="#/feedback" class="btn btn-primary">+ New Feedback</a>' +
            '</div>' +
            '<div class="table-container"><div class="table-responsive"><table class="data-table">' +
                '<thead><tr><th>Subject / Topic</th><th>Course</th><th>Rating</th><th>Feedback Comments</th><th>Date Submitted</th></tr></thead>' +
                '<tbody>' + rows + '</tbody>' +
            '</table></div></div>';
    }

    function renderAdminLogin(app) {
        if (getCurrentAdmin()) {
            navigate('/admin-dashboard');
            return;
        }
        app.innerHTML =
            '<div class="auth-wrapper"><div class="card">' +
                '<div style="text-align:center; margin-bottom:1.5rem;">' +
                    '<div class="card-icon icon-admin" style="margin:0 auto 0.75rem;">A</div>' +
                    '<h2>Admin Portal Login</h2>' +
                    '<p>Sign in to view and manage submitted feedback</p>' +
                '</div>' +
                consumeFlashHtml() +
                '<div id="formError"></div>' +
                '<form id="adminLoginForm">' +
                    '<div class="form-group"><label for="username" class="form-label">Admin Username <span class="required">*</span></label><input type="text" id="username" class="form-control" placeholder="e.g. admin" required></div>' +
                    '<div class="form-group"><label for="password" class="form-label">Password <span class="required">*</span></label><input type="password" id="password" class="form-control" placeholder="Enter admin password" required></div>' +
                    '<div style="margin-top:1.5rem;"><button type="submit" class="btn btn-primary btn-block" style="background:#b45309;">Access Admin Dashboard &rarr;</button></div>' +
                '</form>' +
                '<div class="alert alert-info" style="margin-top:1.5rem; font-size:0.82rem;">' +
                    '<div><strong>Demo Admin:</strong><br>Username: <code>admin</code> | Password: <code>admin123</code></div>' +
                '</div>' +
            '</div></div>';

        document.getElementById('adminLoginForm').addEventListener('submit', function (e) {
            e.preventDefault();
            const username = document.getElementById('username').value.trim();
            const password = document.getElementById('password').value;
            const found = state.admins.find(function (a) {
                return a.username === username && a.password === password;
            });
            if (!found) {
                document.getElementById('formError').innerHTML =
                    '<div class="alert alert-danger"><span>Invalid admin credentials. Please check your username and password.</span></div>';
                return;
            }
            state.currentStudentRollNo = null;
            state.currentAdminUsername = found.username;
            saveState();
            navigate('/admin-dashboard');
        });
    }

    function exportCsv(rows) {
        const header = ['ID', 'Student Name', 'Roll Number', 'Course', 'Subject', 'Rating', 'Feedback Comments', 'Submitted Date'];
        const lines = [header.map(function (h) { return '"' + h + '"'; }).join(',')];
        rows.forEach(function (f) {
            const vals = [f.id, f.studentName, f.rollNo, f.course, f.subject, f.rating + '/5', f.feedbackText, f.submittedAt];
            lines.push(vals.map(function (v) {
                return '"' + String(v).replace(/\r?\n/g, ' ').replace(/"/g, '""') + '"';
            }).join(','));
        });
        const blob = new Blob(['\uFEFF' + lines.join('\n')], { type: 'text/csv;charset=utf-8;' });
        const link = document.createElement('a');
        link.download = 'Student_Feedback_Report.csv';
        link.href = URL.createObjectURL(blob);
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
        URL.revokeObjectURL(link.href);
    }

    function renderAdminDashboard(app) {
        const admin = getCurrentAdmin();
        if (!admin) {
            flash = { type: 'danger', text: 'Admin authentication required.' };
            navigate('/admin-login');
            return;
        }

        const totalFeedback = state.feedbacks.length;
        const totalStudents = state.students.length;
        const avgRating = totalFeedback
            ? (state.feedbacks.reduce(function (sum, f) { return sum + f.rating; }, 0) / totalFeedback).toFixed(1)
            : '0.0';

        const q = adminSearchQuery.toLowerCase().trim();
        const filtered = state.feedbacks.filter(function (f) {
            if (adminCourseFilter !== 'ALL' && f.course !== adminCourseFilter) return false;
            if (!q) return true;
            const hay = (f.studentName + ' ' + f.rollNo + ' ' + f.course + ' ' + f.subject + ' ' + f.feedbackText).toLowerCase();
            return hay.indexOf(q) !== -1;
        });

        const courseOpts = '<option value="ALL"' + (adminCourseFilter === 'ALL' ? ' selected' : '') + '>All Courses</option>' +
            COURSES.map(function (c) {
                return '<option value="' + esc(c) + '"' + (adminCourseFilter === c ? ' selected' : '') + '>' + esc(c) + '</option>';
            }).join('');

        const rowsHtml = filtered.length
            ? filtered.map(function (f) {
                return '<tr>' +
                    '<td style="color:var(--text-secondary); font-weight:bold;">' + f.id + '</td>' +
                    '<td><strong>' + esc(f.studentName) + '</strong></td>' +
                    '<td><code>' + esc(f.rollNo) + '</code></td>' +
                    '<td><span class="badge badge-course">' + esc(f.course) + '</span></td>' +
                    '<td>' + esc(f.subject) + '</td>' +
                    '<td><span class="stars">' + stars(f.rating) + '</span> <span class="badge badge-rating">' + f.rating + '/5</span></td>' +
                    '<td style="max-width:320px; line-height:1.4;">' + esc(f.feedbackText) + '</td>' +
                    '<td style="color:var(--text-secondary); font-size:0.8rem; white-space:nowrap;">' + esc(f.submittedAt) + '</td>' +
                    '<td style="text-align:center;"><button type="button" class="btn btn-danger btn-sm delete-btn" data-id="' + f.id + '">Delete</button></td>' +
                '</tr>';
            }).join('')
            : '<tr><td colspan="9" style="text-align:center; padding:3rem; color:var(--text-secondary);">No feedback records match the current filter.</td></tr>';

        app.innerHTML =
            consumeFlashHtml() +
            '<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:2rem; flex-wrap:wrap; gap:1rem;">' +
                '<div><h2>Feedback Dashboard</h2><p style="color:var(--text-secondary);">Review, filter, search, and export submitted student evaluations</p></div>' +
                '<button type="button" class="btn btn-outline" id="exportCsvBtn">Export CSV Report</button>' +
            '</div>' +
            '<div class="stats-grid">' +
                '<div class="stat-card"><div class="stat-icon" style="background:#dbeafe; color:#1d4ed8;">#</div><div class="stat-info"><h3>' + totalFeedback + '</h3><p>Total Submissions</p></div></div>' +
                '<div class="stat-card"><div class="stat-icon" style="background:#dcfce7; color:#15803d;">S</div><div class="stat-info"><h3>' + totalStudents + '</h3><p>Registered Students</p></div></div>' +
                '<div class="stat-card"><div class="stat-icon" style="background:#fef3c7; color:#b45309;">&#9733;</div><div class="stat-info"><h3>' + avgRating + ' <small style="font-size:1rem; color:var(--text-secondary);">/ 5.0</small></h3><p>Average Rating</p></div></div>' +
            '</div>' +
            '<div class="table-container">' +
                '<div class="table-header">' +
                    '<div class="table-title">Submitted Feedbacks (' + filtered.length + ')</div>' +
                    '<div class="table-actions">' +
                        '<label for="courseFilter" style="font-size:0.85rem; font-weight:600; color:var(--text-secondary);">Course:</label>' +
                        '<select id="courseFilter" class="form-control" style="padding:0.45rem 0.75rem; font-size:0.85rem; width:auto;">' + courseOpts + '</select>' +
                        '<input type="text" id="tableSearch" class="search-input" placeholder="Search name, roll no, or text..." value="' + esc(adminSearchQuery) + '">' +
                    '</div>' +
                '</div>' +
                '<div class="table-responsive"><table class="data-table" id="feedbackTable">' +
                    '<thead><tr><th style="width:50px;">#ID</th><th>Student Name</th><th>Roll Number</th><th>Course</th><th>Subject / Area</th><th>Rating</th><th>Feedback Comments</th><th>Submitted Date</th><th style="text-align:center;">Action</th></tr></thead>' +
                    '<tbody>' + rowsHtml + '</tbody>' +
                '</table></div>' +
            '</div>';

        document.getElementById('courseFilter').addEventListener('change', function (e) {
            adminCourseFilter = e.target.value;
            renderAdminDashboard(app);
        });

        const searchEl = document.getElementById('tableSearch');
        searchEl.addEventListener('input', function (e) {
            adminSearchQuery = e.target.value;
            const pos = e.target.selectionStart;
            renderAdminDashboard(app);
            const nextSearch = document.getElementById('tableSearch');
            if (nextSearch) {
                nextSearch.focus();
                nextSearch.setSelectionRange(pos, pos);
            }
        });

        document.getElementById('exportCsvBtn').addEventListener('click', function () {
            exportCsv(filtered);
        });

        app.querySelectorAll('.delete-btn').forEach(function (btn) {
            btn.addEventListener('click', function () {
                const id = parseInt(btn.getAttribute('data-id'), 10);
                if (!window.confirm('Delete feedback #' + id + '?')) return;
                state.feedbacks = state.feedbacks.filter(function (f) { return f.id !== id; });
                saveState();
                flash = { type: 'success', text: 'Feedback record #' + id + ' deleted.' };
                renderAdminDashboard(app);
            });
        });
    }

    function render() {
        renderNavbar();
        const app = document.getElementById('app');
        const route = (window.location.hash || '#/').replace(/^#/, '');

        switch (route) {
            case '/':
                renderHome(app);
                break;
            case '/student-login':
                renderStudentLogin(app);
                break;
            case '/student-register':
                renderStudentRegister(app);
                break;
            case '/feedback':
                renderFeedbackForm(app);
                break;
            case '/feedback-success':
                renderFeedbackSuccess(app);
                break;
            case '/my-feedback':
                renderMyFeedback(app);
                break;
            case '/admin-login':
                renderAdminLogin(app);
                break;
            case '/admin-dashboard':
                renderAdminDashboard(app);
                break;
            default:
                renderHome(app);
        }
    }

    document.getElementById('resetDemoBtn').addEventListener('click', function () {
        if (!window.confirm('Reset demo accounts and feedback entries to default sample data?')) return;
        state = defaultState();
        adminCourseFilter = 'ALL';
        adminSearchQuery = '';
        lastSubmitted = null;
        saveState();
        flash = { type: 'info', text: 'Sample data has been reset.' };
        navigate('/');
    });

    window.addEventListener('hashchange', render);
    render();
})();
