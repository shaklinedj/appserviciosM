# Contributing to AppServiciosM

Thank you for your interest in contributing to AppServiciosM! This document provides guidelines and instructions for contributing.

## 🤝 Code of Conduct

- Be respectful and inclusive
- Provide constructive feedback
- Focus on what is best for the community
- Show empathy towards other community members

## 🚀 Getting Started

1. **Fork the repository**
   ```bash
   # Click "Fork" on GitHub
   git clone https://github.com/YOUR_USERNAME/appserviciosM.git
   cd appserviciosM
   ```

2. **Set up development environment**
   ```bash
   # Install dependencies
   melos bootstrap
   
   # Set up pre-commit hooks (optional)
   git config core.hooksPath .githooks
   ```

3. **Create a branch**
   ```bash
   git checkout -b feature/your-feature-name
   # or
   git checkout -b fix/your-bug-fix
   ```

## 📝 Development Workflow

### 1. Code Standards

#### Dart/Flutter
- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Use `flutter analyze` to check for issues
- Format code with `dart format .`
- Run tests before committing

```bash
# Analyze all packages
melos analyze

# Format all packages
melos format

# Run all tests
melos test
```

#### TypeScript (Cloud Functions)
- Follow ESLint rules configured in `.eslintrc.json`
- Use TypeScript strict mode
- Lint before committing

```bash
cd functions
npm run lint
npm run build
```

### 2. Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

**Examples:**
```bash
feat(mobile): add booking cancellation flow
fix(functions): correct payment split calculation
docs(readme): update setup instructions
refactor(web): simplify dashboard state management
```

### 3. Pull Request Process

1. **Update your branch**
   ```bash
   git fetch upstream
   git rebase upstream/main
   ```

2. **Run all checks**
   ```bash
   # Format
   melos format
   
   # Analyze
   melos analyze
   
   # Test
   melos test
   ```

3. **Push your changes**
   ```bash
   git push origin feature/your-feature-name
   ```

4. **Create Pull Request**
   - Go to GitHub and create a PR
   - Fill in the PR template
   - Link related issues
   - Request reviews

5. **Address feedback**
   - Make requested changes
   - Push updates to your branch
   - Respond to comments

## 🏗️ Project Structure

```
appserviciosM/
├── packages/
│   ├── mobile/          # Flutter mobile app
│   ├── web/            # Flutter web admin
│   └── shared/core/    # Shared models and logic
├── functions/          # Cloud Functions
└── docs/              # Documentation
```

## 🎨 UI/UX Guidelines

### Mobile App
- Follow Material Design 3 guidelines
- Support both light and dark themes
- Ensure accessibility (WCAG 2.1 Level AA)
- Test on multiple screen sizes

### Web Admin
- Responsive design (desktop, tablet)
- Clear data visualization
- Keyboard navigation support
- Loading states for async operations

## 🧪 Testing Guidelines

### Unit Tests
- Test business logic
- Mock external dependencies
- Aim for >80% coverage on critical paths

```dart
test('should calculate payment split correctly', () {
  final amount = 100.0;
  final platformFee = amount * 0.15;
  final professionalAmount = amount * 0.85;
  
  expect(platformFee, equals(15.0));
  expect(professionalAmount, equals(85.0));
});
```

### Integration Tests
- Test critical user flows
- Use Firebase Emulator Suite

```dart
testWidgets('complete booking flow', (tester) async {
  // Test booking creation, payment, and chat
});
```

### Widget Tests
- Test UI components
- Verify interactions

```dart
testWidgets('login button triggers authentication', (tester) async {
  await tester.pumpWidget(MyApp());
  await tester.tap(find.byType(ElevatedButton));
  await tester.pump();
  
  // Verify authentication was called
});
```

## 🔒 Security Guidelines

### Firebase Security
- Never commit API keys or secrets
- Use environment variables
- Test security rules with emulator

### Code Security
- Validate all user inputs
- Sanitize data before display
- Use parameterized queries
- Keep dependencies updated

### Data Privacy
- Follow GDPR/privacy laws
- Minimize data collection
- Encrypt sensitive data
- Provide data export/deletion

## 📚 Documentation

### Code Documentation
- Document public APIs
- Add JSDoc/DartDoc comments
- Include usage examples

```dart
/// Processes a payment for a booking with automatic split.
///
/// The payment is split with 85% going to the professional
/// and 15% going to the platform.
///
/// Throws [FirebaseFunctionsException] if payment fails.
///
/// Example:
/// ```dart
/// await processPayment(
///   bookingId: 'abc123',
///   paymentMethodId: 'pm_123',
/// );
/// ```
Future<void> processPayment({
  required String bookingId,
  required String paymentMethodId,
}) async {
  // Implementation
}
```

### README Updates
- Update README for new features
- Add configuration instructions
- Include troubleshooting tips

## 🐛 Bug Reports

Use the GitHub issue template:

```markdown
**Describe the bug**
A clear description of the bug.

**To Reproduce**
Steps to reproduce:
1. Go to '...'
2. Click on '....'
3. See error

**Expected behavior**
What should happen.

**Screenshots**
If applicable.

**Environment:**
 - Device: [e.g. iPhone 12]
 - OS: [e.g. iOS 15]
 - App Version: [e.g. 1.0.0]

**Additional context**
Any other relevant information.
```

## ✨ Feature Requests

Use the GitHub feature request template:

```markdown
**Is your feature request related to a problem?**
A clear description of the problem.

**Describe the solution you'd like**
How you envision the feature working.

**Describe alternatives considered**
Other approaches you've thought about.

**Additional context**
Mockups, examples, or other context.
```

## 🎯 Areas for Contribution

### High Priority
- [ ] Mobile app authentication flows
- [ ] Web dashboard data visualization
- [ ] Payment refund functionality
- [ ] Push notifications implementation
- [ ] Search and filtering improvements

### Medium Priority
- [ ] Internationalization (i18n)
- [ ] Accessibility improvements
- [ ] Performance optimizations
- [ ] Additional payment methods
- [ ] Advanced analytics

### Good First Issues
- [ ] UI polish and animations
- [ ] Documentation improvements
- [ ] Test coverage increase
- [ ] Code refactoring
- [ ] Bug fixes

## 📞 Getting Help

- **Discord**: Join our community server
- **GitHub Discussions**: Ask questions
- **Email**: dev@appserviciosm.com

## 🎉 Recognition

Contributors will be:
- Added to CONTRIBUTORS.md
- Mentioned in release notes
- Given credit in documentation

Thank you for contributing! 💜
