# Trampoline Park Waiver & Injury Tracking

A comprehensive blockchain-based platform for processing liability waivers, documenting incidents, tracking safety metrics, implementing protocols, and minimizing liability exposure in indoor recreation facilities.

## Overview

This smart contract system provides trampoline parks and indoor recreation facilities with a decentralized solution for managing participant waivers, incident documentation, and safety protocol enforcement. The platform ensures transparency, immutability, and comprehensive risk management.

## Features

### Waiver Processing
- Register and store digital liability waivers for all participants
- Capture participant information, emergency contacts, and medical conditions
- Track waiver signatures with timestamps and verification status
- Maintain guardian consent records for minors
- Link waivers to specific visit sessions for audit trails

### Incident Documentation
- Create detailed incident reports with injury descriptions and severity levels
- Record witness statements and staff observations
- Document immediate response actions taken
- Track incident locations within the facility
- Associate incidents with participant waivers for liability analysis

### Safety Metrics Tracking
- Monitor incident frequency across facility zones
- Track injury types and severity distributions
- Analyze safety trends over time periods
- Generate risk assessment scores for equipment and areas
- Measure protocol compliance rates

### Protocol Implementation
- Register safety protocols and operational procedures
- Track staff training and certification requirements
- Document protocol updates and version history
- Monitor protocol adherence in incident responses
- Schedule regular safety audits and inspections

### Liability Management
- Link incidents to signed waivers for legal protection
- Generate compliance reports for insurance purposes
- Track facility maintenance and safety improvements
- Document corrective actions taken after incidents
- Maintain audit trail for regulatory compliance

## Smart Contract Architecture

The system uses a comprehensive contract managing all aspects of waiver and safety operations:

- **Waiver Registry**: Participant waiver records with signatures and medical info
- **Incident Tracking**: Detailed incident reports with injury documentation
- **Safety Protocols**: Operational procedures and compliance tracking
- **Staff Records**: Training certifications and protocol knowledge
- **Facility Zones**: Area-specific risk profiles and equipment tracking

## Use Cases

- **Daily Operations**: Process participant check-ins and waiver verification
- **Incident Response**: Document injuries and implement emergency protocols
- **Risk Management**: Analyze safety data and identify improvement areas
- **Insurance Compliance**: Generate reports demonstrating safety measures
- **Legal Protection**: Maintain comprehensive waiver and incident records

## Technical Stack

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Data Storage**: On-chain storage for critical waiver and incident data

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for contract deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Trampoline-park-waiver-injury-tracking

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Running Tests

```bash
# Execute contract tests
clarinet test

# Run specific test file
clarinet test tests/<test-file>_test.ts
```

## Contract Deployment

1. Configure deployment settings in `Clarinet.toml`
2. Set up network configurations in `settings/` directory
3. Deploy to devnet for testing:
   ```bash
   clarinet integrate
   ```
4. Deploy to testnet/mainnet using Clarinet or deployment tools

## Usage Examples

### Processing Waiver
```clarity
;; Register a participant waiver
(contract-call? .trampoline-safety-coordinator process-waiver
  "John Doe"
  u25
  "555-0100"
  "No known medical conditions"
  true)
```

### Documenting Incident
```clarity
;; Create incident report
(contract-call? .trampoline-safety-coordinator document-incident
  u1001
  "Main jump area"
  "Ankle sprain from landing"
  u2
  "Ice applied, parent contacted")
```

### Tracking Safety Metrics
```clarity
;; Generate zone safety score
(contract-call? .trampoline-safety-coordinator get-zone-safety-score
  "Dodgeball court")
```

## Data Models

### Waiver Record
- Waiver ID (unique identifier)
- Participant name and age
- Emergency contact information
- Medical conditions disclosure
- Guardian consent (for minors)
- Signature timestamp
- Associated visit sessions

### Incident Report
- Incident ID
- Participant waiver reference
- Location and timestamp
- Injury description
- Severity level (1-5)
- Witness statements
- Response actions taken
- Staff member reporting

### Safety Protocol
- Protocol ID
- Protocol name and version
- Description and requirements
- Implementation date
- Required training certifications
- Audit schedule
- Compliance tracking

## Security Considerations

- Access control for incident report modifications
- Authorization checks for waiver processing
- Validation of staff credentials for protocol updates
- Protection against unauthorized data access
- Audit trail for all safety-related transactions
- Privacy protection for participant medical information

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## License

This project is open source and available under the MIT License.

## Support

For issues, questions, or contributions, please open an issue in the GitHub repository.

## Acknowledgments

Built for the indoor recreation industry to enhance participant safety and minimize liability through transparent, immutable record-keeping.
