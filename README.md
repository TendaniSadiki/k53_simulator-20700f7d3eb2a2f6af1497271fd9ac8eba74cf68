# K53 Simulator - South African Driver's License Test App

A comprehensive Flutter application designed to help users prepare for the South African K53 driver's license test. Features include interactive practice tests, AI-powered assistance, progress tracking, and user authentication with Supabase.

## 🚀 Features

- **Interactive Practice Tests**: Hundreds of K53 multiple-choice questions
- **AI-Powered Assistance**: Get instant answers to driving questions
- **User Authentication**: Secure signup/login with Supabase Auth
- **Progress Tracking**: Monitor scores and identify weak areas
- **Onboarding Flow**: Guided introduction for new users
- **Responsive Design**: Works on both mobile and web platforms

## 📋 Prerequisites

- Flutter SDK (version 3.0.0 or higher)
- Dart SDK (version 2.17.0 or higher)
- Node.js (for backend AI service)
- Supabase account
- Ollama (for local AI processing)

## 🛠️ Setup Instructions

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd k53_simulator
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Supabase Database Setup

#### Create a Supabase Project
1. Go to [supabase.com](https://supabase.com) and create a new project
2. Note your project URL and anon key from the API settings

#### Run Database Schema Scripts
Execute these SQL scripts in your Supabase SQL editor:

**A. Basic Schema Setup** ([`supabase_setup.sql`](supabase_setup.sql)):
```sql
-- Run the entire content of supabase_setup.sql
```

**B. K53 Questions Data** ([`k53_questions_setup.sql`](k53_questions_setup.sql)):
```sql
-- Run the entire content of k53_questions_setup.sql
```

### 4. Environment Configuration

Create or update the environment file in the assets folder:

**File**: [`assets/.env`](assets/.env)
```
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-supabase-anon-key
```

Make sure to include this file in your `pubspec.yaml` assets:
```yaml
flutter:
  assets:
    - assets/.env
```

### 5. Backend AI Service Setup

The app includes an optional AI backend service for enhanced functionality:

```bash
cd backend
npm install
npm start
```

The backend service runs on port 3000 by default and provides:
- Ollama integration for AI responses
- Session management
- Chat history storage

### 6. Run the Application

```bash
flutter run
```

## 📁 Project Structure

```
k53_simulator/
├── lib/                    # Flutter application code
│   ├── constants/         # App styling and constants
│   ├── models/           # Data models
│   ├── screens/          # UI screens
│   └── services/         # Business logic and API calls
├── backend/              # Node.js AI backend service
│   ├── routes/           # API route handlers
│   └── services/         # Backend services
├── assets/               # Static assets
│   └── .env             # Environment variables
├── supabase_setup.sql    # Database schema setup
└── k53_questions_setup.sql # Sample questions data
```

## 🔧 Database Schema

The application uses the following Supabase tables:

### Users Table
- Stores user profiles and authentication data
- Tracks onboarding completion status

### Sessions Table  
- Manages chat session history
- Stores AI conversation context

### K53 Questions Table
- Contains multiple-choice questions for practice tests
- Includes categories, difficulty levels, and explanations

### Shares Table
- Tracks shared sessions for analytics

## 🌐 API Endpoints

### Backend Service (Port 3000)
- `POST /api/sessions` - Create new chat session
- `POST /api/ollama/chat` - Send message to AI
- `DELETE /api/sessions/:id` - End session

### Supabase Integration
- Authentication via Supabase Auth
- Real-time database operations
- User profile management

## 🎨 Styling System

The app uses a consistent design system defined in [`lib/constants/app_styles.dart`](lib/constants/app_styles.dart):
- Color palette with primary, secondary, and semantic colors
- Typography system with heading and body text styles
- Consistent spacing and border radii
- Theme data for light/dark mode support

## 🤖 AI Integration

The app integrates with Ollama for local AI processing:
- Uses DeepSeek Coder model for responses
- Maintains session context for conversations
- Provides intelligent answers to driving questions

## 📱 Screens

- **AuthScreen**: User authentication (login/signup)
- **OnboardingScreen**: App introduction for new users  
- **HomeScreen**: Main dashboard with test options
- **QuizScreen**: Interactive practice tests
- **ChatScreen**: AI-powered assistance
- **ProfileScreen**: User profile management
- **EmailVerificationScreen**: Email confirmation flow

## 🚦 Navigation Flow

1. **First Launch**: Authentication → Email Verification → Onboarding → Home
2. **Returning Users**: Authentication → Home (if email verified)
3. **New Users**: Show onboarding after first login completion

## 🔒 Security Notes

- Environment variables are stored in `assets/.env` (not version controlled)
- Supabase Row Level Security (RLS) should be enabled in production
- API keys are managed through Supabase authentication

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 🆘 Support

If you encounter any issues:
1. Check that all environment variables are properly set
2. Verify the Supabase database schema is correctly installed
3. Ensure the backend service is running if using AI features
4. Check Flutter doctor for any environment issues

---

**Happy Learning!** 🚗📚
