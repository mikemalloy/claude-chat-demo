# Claude Chat Demo

A Flutter application that provides a chat interface for interacting with Claude via the Anthropic API.

## Features

- 💬 Real-time chat with Claude AI
- 🎨 Material 3 design with dynamic theming
- 🌙 Dark mode support
- 💾 Conversation persistence
- ⚙️ Configurable settings (API key, model, temperature, max tokens)
- 📱 Responsive design for phones and tablets
- 🔒 Secure API key management
- 📋 Copy messages with long press
- ⏰ Message timestamps
- 🔄 Retry failed messages
- ✨ Markdown rendering for Claude's responses

## Getting Started

### Prerequisites

- Flutter SDK (>= 3.0.0)
- Dart SDK
- iOS/Android development environment set up
- Claude API key from [console.anthropic.com](https://console.anthropic.com)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd claude_chat_demo
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure your API key:

   **Option 1: Using .env file (Development)**
   - Edit the `.env` file in the project root
   - Replace `your_api_key_here` with your actual Claude API key

   **Option 2: Using Settings Screen (Production)**
   - Run the app
   - Navigate to Settings (gear icon)
   - Enter your API key and save

4. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── message.dart         # Message data model
├── services/
│   └── claude_api_service.dart  # Claude API integration
├── providers/
│   └── chat_provider.dart   # State management
├── screens/
│   ├── chat_screen.dart     # Main chat interface
│   └── settings_screen.dart # Settings configuration
└── widgets/
    ├── message_bubble.dart  # Message display widget
    └── chat_input.dart      # Message input widget
```

## Configuration

### Available Models

- Claude 3.5 Sonnet (Recommended)
- Claude 3 Opus
- Claude 3 Sonnet
- Claude 3 Haiku

### Settings

- **API Key**: Your Anthropic API key
- **Model**: Choose the Claude model to use
- **Max Tokens**: Maximum response length (default: 1000)
- **Temperature**: Response creativity (0.0 - 1.0, default: 0.7)

## Testing

Run the test suite:
```bash
flutter test
```

## Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## Security Notes

- API keys are stored locally using SharedPreferences
- Never commit your `.env` file with real API keys
- The `.env` file is included in `.gitignore`
- Consider implementing additional encryption for production use

## Troubleshooting

### Common Issues

1. **"API key not configured" error**
   - Ensure you've added your API key in Settings or `.env` file
   - Verify the API key is valid at console.anthropic.com

2. **Rate limit errors**
   - Wait a moment before sending new messages
   - Consider upgrading your API plan

3. **Network errors**
   - Check your internet connection
   - Verify the API endpoint is accessible

## Future Enhancements

- [ ] Multiple conversation management
- [ ] Export conversations as markdown/JSON
- [ ] Token usage tracking
- [ ] Voice input/output
- [ ] Image support for vision-capable models
- [ ] Code syntax highlighting
- [ ] Stop generation button
- [ ] Conversation search

## License

This project is for demonstration purposes. Please review Anthropic's terms of service for API usage.

## Acknowledgments

- Built with Flutter and the Anthropic Claude API
- Uses Material 3 design system
- Provider for state management
- flutter_markdown for rich text rendering