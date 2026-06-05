InternGo 🚀

A dual-role internship platform that connects **Internship Seekers** with **Providers**.  
Built with Flutter (mobile UI), Node.js + Express (backend API), and MySQL (database).


📱 Features

Seeker Side
- Browse and search internships from live database
- Filter by category (Technology, Design, Marketing, etc.)
- View full internship details (description, requirements, skills)
- Apply to internships with one tap
- Save and favourite internships
- Track application status (Pending / Reviewed / Shortlisted / Accepted / Rejected)

Provider Side
- Post new internships (saved to MySQL database)
- Manage active listings (edit / delete)
- Save drafts and publish later
- View all received applications
- Update application status in real time
- Dashboard with analytics (total listings, applicants, drafts)



🛠 Technologies Used

| Layer      | Technology                        |
|------------|-----------------------------------|
| Frontend   | Flutter, Dart, Provider           |
| Backend    | Node.js, Express.js               |
| Database   | MySQL 8                           |
| Auth       | JWT (JSON Web Tokens) + bcrypt    |
| HTTP       | REST API                          |
| Storage    | SharedPreferences (token storage) |



📁 Project Structure

interngo-app/
├── frontend/          # Flutter mobile application
├── backend/           # Node.js + Express REST API
└── database/
└── schema.sql     # MySQL database schema



 ⚙️ Setup Instructions

 1. Database Setup
1. Open MySQL Workbench or run `mysql -u root -p`
2. Run the schema file:
```sql
source /path/to/database/schema.sql
```

 2. Backend Setup
```bash
cd backend
npm install
```
Create a `.env` file:
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=0000
DB_NAME=interngo
PORT=5000
JWT_SECRET=your_secret_key


Start the server:
```bash
npm run dev
```
Backend runs at: `http://localhost:5000`

3. Frontend Setup
```bash
cd frontend
flutter pub get
```
Open `lib/services/api_service.dart` and set your IP:
```dart
// Android emulator
static const String baseUrl = 'http://10.0.2.2:5000/api';

// Real device (use your PC's LAN IP)
static const String baseUrl = 'http://192.168.1.X:5000/api';
```
Run the app:
```bash
flutter run
```


🔑 API Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | /api/auth/register | No | Register user |
| POST | /api/auth/login | No | Login, get JWT |
| GET | /api/internships | No | Get all internships |
| GET | /api/internships/:id | No | Get single internship |
| POST | /api/internships | Yes | Post new internship |
| DELETE | /api/internships/:id | Yes | Delete internship |
| POST | /api/applications | Yes | Apply to internship |
| GET | /api/applications/my | Yes | My applications |
| GET | /api/applications/provider | Yes | Received applications |
| PATCH | /api/applications/:id/status | Yes | Update status |

👨‍💻 Developer
Mian Fardan Razzaque — SZABIST University 