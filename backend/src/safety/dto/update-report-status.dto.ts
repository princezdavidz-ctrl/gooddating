import { IsIn } from 'class-validator';

export class UpdateReportStatusDto {
  @IsIn(['UNDER_REVIEW', 'RESOLVED', 'DISMISSED'])
  status!: 'UNDER_REVIEW' | 'RESOLVED' | 'DISMISSED';
}
