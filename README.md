
## Overview

BuildX is a transparent blockchain-based ledger system designed to verify and track material sourcing throughout the construction supply chain. This smart contract provides an immutable record of material origins, supplier credentials, quality certifications, and chain of custody for construction materials.

## Purpose

The construction industry faces significant challenges with material authenticity, sourcing transparency, and supply chain verification. BuildX addresses these issues by:

- Recording verifiable material origin and supplier information
- Tracking material batches through the supply chain
- Maintaining certification and quality inspection records
- Enabling stakeholders to verify material authenticity
- Creating an immutable audit trail for compliance

## Features

### Material Registration
- Register new materials with detailed sourcing information
- Record supplier credentials and certifications
- Track material specifications and quantities
- Assign unique identifiers to material batches

### Supply Chain Tracking
- Document material transfers between parties
- Record inspection results and quality checks
- Track location and custody changes
- Maintain timestamp records for all events

### Verification System
- Verify material authenticity and origin
- Check supplier credentials and certifications
- Review complete material history
- Validate compliance with standards

### Access Control
- Owner-managed supplier authorization
- Role-based permissions for recording data
- Public read access for transparency
- Protected write operations for data integrity

## Contract Architecture

The BuildX contract manages:
- **Suppliers**: Authorized entities who can register materials
- **Materials**: Individual material batches with sourcing details
- **Transfers**: Chain of custody records
- **Inspections**: Quality verification records
- **Certifications**: Compliance and standard certifications

## Use Cases

1. **General Contractors**: Verify material sourcing before accepting deliveries
2. **Project Owners**: Ensure compliance with green building standards
3. **Regulatory Bodies**: Audit material origins for compliance verification
4. **Insurance Companies**: Assess risk based on material quality records
5. **Suppliers**: Demonstrate transparency and build trust

## Technical Details

- Built with Clarity smart contract language
- Deployed on Stacks blockchain
- Immutable record keeping
- Gas-efficient operations
- No external dependencies

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm

### Installation

```bash
cd buildx
npm install
```

### Checking Contracts

```bash
clarinet check
```

### Running Tests

```bash
npm test
```

## Contract Functions

### Administrative Functions
- `register-supplier`: Add authorized suppliers to the system
- `revoke-supplier`: Remove supplier authorization
- `update-contract-owner`: Transfer contract ownership

### Material Management
- `register-material`: Record new material batch with sourcing details
- `transfer-material`: Document material custody transfers
- `record-inspection`: Add quality inspection results
- `add-certification`: Attach compliance certifications

### Query Functions
- `get-material-details`: Retrieve complete material information
- `get-supplier-info`: Check supplier credentials
- `get-transfer-history`: View custody chain
- `verify-material-origin`: Validate sourcing claims

## Data Integrity

All records in BuildX are:
- Immutable once written
- Timestamped automatically
- Cryptographically secured
- Publicly verifiable

## License

MIT License

## Contributing

Contributions are welcome. Please ensure all contracts pass `clarinet check` before submitting.

## Support

For issues and questions, please open an issue in the repository.
