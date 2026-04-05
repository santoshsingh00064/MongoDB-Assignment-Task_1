-- use Database
use Zenclass

--create collections

db.createCollection("users")
db.createCollection("codekata")
db.createCollection("attendance")
db.createCollection("topics")
db.createCollection("tasks")
db.createCollection("company_drives")
db.createCollection("mentors")


-- Users
db.users.insertMany([
  { _id: 1, name: "Abi", email: "Abi@gmail.com", batch: "Z1", mentor_id: 101 },
  { _id: 2, name: "Kumar", email: "kumar@gmail.com", batch: "Z2", mentor_id: 101 },
  { _id: 3, name: "Shiva", email: "shiva@gmail.com", batch: "Z1", mentor_id: 102 }
])

-- CodeKata
db.codekata.insertMany([
  { user_id: 1, problems_solved: 50 },
  { user_id: 2, problems_solved: 30 },
  { user_id: 3, problems_solved: 70 }
])

-- Attendance
db.attendance.insertMany([
  { user_id: 1, date: ISODate("2020-10-16"), status: "present" },
  { user_id: 2, date: ISODate("2020-10-18"), status: "absent" },
  { user_id: 3, date: ISODate("2020-10-20"), status: "absent" }
])

-- Topics
db.topics.insertMany([
  { topic_name: "MongoDB Basics", date: ISODate("2020-10-05") },
  { topic_name: "Node.js Intro", date: ISODate("2020-10-15") },
  { topic_name: "React Fundamentals", date: ISODate("2020-11-01") }
])

-- Tasks
db.tasks.insertMany([
  { task_name: "MongoDB Assignment", user_id: 1, submitted: true, date: ISODate("2020-10-06") },
  { task_name: "Node.js Project", user_id: 2, submitted: false, date: ISODate("2020-10-16") },
  { task_name: "React App", user_id: 3, submitted: false, date: ISODate("2020-11-02") }
])

-- Company Drives
db.company_drives.insertMany([
  { company_name: "Google", date: ISODate("2020-10-20"), students: [1, 2] },
  { company_name: "Microsoft", date: ISODate("2020-10-25"), students: [2, 3] },
  { company_name: "Amazon", date: ISODate("2020-11-05"), students: [1, 3] }
])

-- Mentors
db.mentors.insertMany([
  { mentor_id: 101, name: "Venkat", mentee_count: 20 },
  { mentor_id: 102, name: "Malar", mentee_count: 10 }
])




-- 1. Find all the topics and tasks which are thought in the month of October

Zenclass > db.topics.find({ date: { $gte: ISODate("2020-10-01"), $lte: ISODate("2020-10-31") } },{_id:0})
[
  {
    topic_name: 'MongoDB Basics',
    date: ISODate('2020-10-05T00:00:00.000Z')
  },
  {
    topic_name: 'Node.js Intro',
    date: ISODate('2020-10-15T00:00:00.000Z')
  }
]



Zenclass> db.tasks.find({ date: { $gte: ISODate("2020-10-01"), $lte: ISODate("2020-10-31") } },{_id:0})
[
  {
    task_name: 'MongoDB Assignment',
    user_id: 1,
    submitted: true,
    date: ISODate('2020-10-06T00:00:00.000Z')
  },
  {
    task_name: 'Node.js Project',
    user_id: 2,
    submitted: false,
    date: ISODate('2020-10-16T00:00:00.000Z')
  }
]

-- 2. Find all the company drives which appeared between 15 oct-2020 and 31-oct-2020
Zenclass> db.company_drives.find({ date: { $gte: ISODate("2020-10-15"), $lte: ISODate("2020-10-31") } })
[
  {
    _id: ObjectId('6993085d35f4a0e5ed7c2913'),
    company_name: 'Google',
    date: ISODate('2020-10-20T00:00:00.000Z'),
    students: [ 1, 2 ]
  },
  {
    _id: ObjectId('6993085d35f4a0e5ed7c2914'),
    company_name: 'Microsoft',
    date: ISODate('2020-10-25T00:00:00.000Z'),
    students: [ 2, 3 ]
  }
]


-- 3 . Find all the company drives and students who are appeared for the placement.

Zenclass> db.company_drives.aggregate([
   { $lookup: { from: "users", localField: "students", foreignField: "_id", as: "appeared_students" } }
 ])

-- Answer
[
  {
    _id: ObjectId('6993085d35f4a0e5ed7c2913'),
    company_name: 'Google',
    date: ISODate('2020-10-20T00:00:00.000Z'),
    students: [ 1, 2 ],
    appeared_students: [
      {
        _id: 1,
        name: 'Abi',
        email: 'abi@gmail.com',
        batch: 'Z1',
        mentor_id: 101
      },
      {
        _id: 2,
        name: 'Kumar',
        email: 'kumar@gmail.com',
        batch: 'Z2',
        mentor_id: 101
      }
    ]
  },
  {
    _id: ObjectId('6993085d35f4a0e5ed7c2914'),
    company_name: 'Microsoft',
    date: ISODate('2020-10-25T00:00:00.000Z'),
    students: [ 2, 3 ],
    appeared_students: [
      {
        _id: 2,
        name: 'Kumar',
        email: 'kumar@gmail.com',
        batch: 'Z2',
        mentor_id: 101
      },
      {
        _id: 3,
        name: 'Shiva',
        email: 'shiva@gmail.com',
        batch: 'Z1',
        mentor_id: 102
      }
    ]
  },
  {
    _id: ObjectId('6993085d35f4a0e5ed7c2915'),
    company_name: 'Amazon',
    date: ISODate('2020-11-05T00:00:00.000Z'),
    students: [ 1, 3 ],
    appeared_students: [
      {
        _id: 3,
        name: 'Shiva',
        email: 'shiva@gmail.com',
        batch: 'Z1',
        mentor_id: 102
      },
      {
        _id: 1,
        name: 'Abi',
        email: 'abi@gmail.com',
        batch: 'Z1',
        mentor_id: 101
      }
    ]
  }
]

-- 4. Find the number of problems solved by the user in codekata
Zenclass> db.codekata.aggregate([
   {
     $group: {
       _id: "$user_id",
       totalProblems: { $sum: "$problems_solved" }
    }
   },
   {
     $project: {
       _id: 0,
       user_id: "$_id",
       totalProblems: 1
     }
   }
 ])

-- Answer
[
  { totalProblems: 70, user_id: 3 },
  { totalProblems: 50, user_id: 1 },
  { totalProblems: 30, user_id: 2 }
]

-- 5. Find all the mentors with who has the mentee's count more than 15

Zenclass> db.mentors.find({ mentee_count: { $gt: 15 } })

-- Answer
[
  {
    _id: ObjectId('6993089835f4a0e5ed7c2916'),
    mentor_id: 101,
    name: 'Venkat',
    mentee_count: 20
  }
]


-- 6. Find the number of users who are absent and 
-- task is not submitted  between 15 oct-2020 and 31-oct-2020

db.attendance.aggregate([ 
    { $match: { date: { $gte: ISODate("2020-10-15"), $lte: ISODate("2020-10-31") }, status: "absent" } }, 
    { $lookup: { from: "tasks", localField: "user_id", foreignField: "user_id", as: "user_tasks" } }, 
    { $match: { "user_tasks.submitted": false } }, { $count: "absent_and_not_submitted" } 
])

--Answer:
[ { absent_and_not_submitted: 2 } ]