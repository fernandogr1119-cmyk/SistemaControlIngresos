import { Component, ViewEncapsulation } from '@angular/core';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { SharedModule } from 'src/app/theme/shared/shared.module';

import { NzTableModule, NzTableComponent } from 'ng-zorro-antd/table';
import { NzDropDownModule } from 'ng-zorro-antd/dropdown';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTabsModule } from 'ng-zorro-antd/tabs';

import * as XLSX from 'xlsx';
import * as pdfMake from 'pdfmake/build/pdfmake';
import * as pdfFonts from 'pdfmake/build/vfs_fonts';
(pdfMake as any).vfs = pdfFonts.pdfMake.vfs;
import { headerImageBase64, footerImageBase64 } from '../../default/dashboard/images';

import { ReportsService } from 'src/app/services/reports-service/reports.service';
import { ServiceService } from 'src/app/services/service-service/service.service';
import { BidderService } from 'src/app/services/bidder-service/bidder.service';
import { ClientServiceService } from 'src/app/services/client-service/client-service.service';
import { LogService } from 'src/app/services/logs-service/log.service';
import { AuthService } from '../../authentication/login/authService';

interface ColDef {
  header: string;
  key: string;
  type: 'text' | 'money' | 'date' | 'int' | 'unit';
}

@Component({
  selector: 'app-offers-report-page',
  standalone: true,
  imports: [SharedModule, NzTableComponent, NzDropDownModule,
    NzTableModule, NzIconModule, NzButtonModule, NzInputModule, NzSwitchModule,
    FormsModule, NzFormModule, NzInputNumberModule, NzSelectModule, NzTabsModule,
    ReactiveFormsModule],
  templateUrl: './offers-report-page.html',
  styleUrls: ['./offers-report-page.component.scss'],
  encapsulation: ViewEncapsulation.None
})
export default class OffersReportPageComponent {
  user = '';

  // Reporte: Ofertas por servicio
  reportOffersByService: FormGroup;
  listOffersByService: any[] = [];

  // Reporte: Concursos por servicio
  reportContestsByService: FormGroup;
  listContestsByService: any[] = [];

  // Reporte: Servicios no contratados por año (Ofertas)
  reportServicesNotContracted: FormGroup;
  listServicesNotContracted: any[] = [];

  // Reporte: Servicios no contratados por año (Concursos)
  reportServicesNotContractedContests: FormGroup;
  listServicesNotContractedContests: any[] = [];

  // Reporte: Ofertas por rango de montos
  reportOffersByMountRange: FormGroup;
  listOffersByMountRange: any[] = [];

  // Reporte: Concursos por rango de montos
  reportContestsByMountRange: FormGroup;
  listContestsByMountRange: any[] = [];

  // Reporte: Participaciones de una empresa en concursos
  reportOffersContestParticipation: FormGroup;
  listOffersContestParticipation: any[] = [];

  serviceList: any[] = [];
  bidderList: any[] = [];
  clientList: any[] = [];

  reportBiddersByContest: FormGroup;
  listBiddersByContest: any[] = [];

  // Reporte: Historial de Ofertas del Cliente
  reportClientHistory: FormGroup;
  listClientHistoryOffers: any[] = [];

  // Reporte: Historial de Concursos del Cliente
  reportClientHistoryContests: FormGroup;
  listClientHistoryContests: any[] = [];

  reportMonthlyStats: FormGroup;
  listMonthlyStats: any[] = [];

  reportMonthlyDetail: FormGroup;
  listMonthlyDetail: any[] = [];

  // Reporte: Ofertas por Estado
  reportOffersByState: FormGroup;
  listOffersByState: any[] = [];

  // Reporte: Concursos por Estado (Adjudicado / Sin adjudicar)
  reportContestsByState: FormGroup;
  listContestsByState: any[] = [];

  // Reporte: Estadísticas Mensuales de Concursos
  reportContestMonthlyStats: FormGroup;
  listContestMonthlyStats: any[] = [];

  // Reporte: Detalle Mensual de Concursos
  reportContestMonthlyDetail: FormGroup;
  listContestMonthlyDetail: any[] = [];

  // Reporte: Estadísticas de Ofertas por Sector
  reportOfferStatsBySector: FormGroup;
  listOfferStatsBySector: any[] = [];

  // Reporte: Estadísticas de Concursos por Sector
  reportContestStatsBySector: FormGroup;
  listContestStatsBySector: any[] = [];

  offerStateList = ['Aprobado', 'Rechazado', 'Pendiente', 'Caliente'];
  contestStateList = ['Adjudicado', 'Sin adjudicar'];

  constructor(
    private fb: FormBuilder,
    private reportsService: ReportsService,
    private serviceService: ServiceService,
    private bidderService: BidderService,
    private clientService: ClientServiceService,
    private logService: LogService,
    private authService: AuthService
  ) {
    this.user = this.authService.getEmail();

    this.reportOffersByService = this.fb.group({
      id_service: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestsByService = this.fb.group({
      id_service: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportServicesNotContracted = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportServicesNotContractedContests = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportOffersByMountRange = this.fb.group({
      min_amount: [null, Validators.required],
      max_amount: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestsByMountRange = this.fb.group({
      min_amount: [null, Validators.required],
      max_amount: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportOffersContestParticipation = this.fb.group({
      id_bidder: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportBiddersByContest = this.fb.group({
      min_mount: [null, Validators.required],
      max_mount: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportClientHistory = this.fb.group({
      id_client: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportClientHistoryContests = this.fb.group({
      id_client: [null, Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportMonthlyStats = this.fb.group({
      year: [null, Validators.required]
    });

    this.reportMonthlyDetail = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportOffersByState = this.fb.group({
      estado: ['Aprobado', Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestsByState = this.fb.group({
      estado: ['Adjudicado', Validators.required],
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestMonthlyStats = this.fb.group({
      year: [null, Validators.required]
    });

    this.reportContestMonthlyDetail = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportOfferStatsBySector = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.reportContestStatsBySector = this.fb.group({
      start_date: [null, Validators.required],
      end_date: [null, Validators.required]
    });

    this.serviceService.getAllServices().subscribe(list => {
      this.serviceList = list;
    });

    this.bidderService.getAllBidders().subscribe(list => {
      this.bidderList = list;
    });

    this.clientService.getAllClient().subscribe(list => {
      this.clientList = list;
    });
  }

  // ==================== OFERTAS POR SERVICIO ====================
  onSubmitOffersByService(): void {
    if (this.reportOffersByService.invalid) { return; }
    const v = this.reportOffersByService.value;
    this.reportsService.getOffersByService(v.id_service, v.start_date, v.end_date).subscribe(list => {
      this.listOffersByService = list;
    });
  }

  onClearOffersByService(): void {
    this.reportOffersByService.reset();
    this.listOffersByService = [];
  }

  exportOffersByService(format: string): void {
    if (!this.listOffersByService || this.listOffersByService.length === 0) { return; }
    const service = this.serviceList.find((s: any) => s.id_service === this.reportOffersByService.value.id_service);
    const title = `Ofertas por Servicio - ${service?.name ?? ''}`;
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_OFFER', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Clasificación', key: 'tipo_OFERTA', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Honorarios', key: 'honorarios', type: 'money' },
      { header: 'Período', key: 'period', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Fecha', key: 'date_ENTRY', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersByService, title, 'Ofertas por Servicio', 'ofertas_por_servicio');
  }

  // ==================== CONCURSOS POR SERVICIO ====================
  onSubmitContestsByService(): void {
    if (this.reportContestsByService.invalid) { return; }
    const v = this.reportContestsByService.value;
    this.reportsService.getContestsByService(v.id_service, v.start_date, v.end_date).subscribe(list => {
      this.listContestsByService = list;
    });
  }

  onClearContestsByService(): void {
    this.reportContestsByService.reset();
    this.listContestsByService = [];
  }

  exportContestsByService(format: string): void {
    if (!this.listContestsByService || this.listContestsByService.length === 0) { return; }
    const service = this.serviceList.find((s: any) => s.id_service === this.reportContestsByService.value.id_service);
    const title = `Concursos por Servicio - ${service?.name ?? ''}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Tipo', key: 'contest_TYPE', type: 'text' },
      { header: 'Origen', key: 'publication', type: 'text' },
      { header: 'Presupuesto', key: 'budget', type: 'money' },
      { header: 'Ganador', key: 'ganador', type: 'text' },
      { header: 'Año', key: 'contest_YEAR', type: 'int' },
      { header: 'Fecha Adjudicación', key: 'award_DATE', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listContestsByService, title, 'Concursos por Servicio', 'concursos_por_servicio');
  }

  // ==================== SERVICIOS NO CONTRATADOS ====================
  onSubmitServicesNotContracted(): void {
    if (this.reportServicesNotContracted.invalid) { return; }
    const v = this.reportServicesNotContracted.value;
    this.reportsService.getServicesNotContracted(v.start_date, v.end_date, 'ofertas').subscribe(list => {
      this.listServicesNotContracted = list;
    });
  }

  onClearServicesNotContracted(): void {
    this.reportServicesNotContracted.reset();
    this.listServicesNotContracted = [];
  }

  exportServicesNotContracted(format: string): void {
    if (!this.listServicesNotContracted || this.listServicesNotContracted.length === 0) { return; }
    const v = this.reportServicesNotContracted.value;
    const title = `Servicios no Contratados en Ofertas ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Id Servicio', key: 'id_SERVICE', type: 'int' },
      { header: 'Servicio', key: 'servicio', type: 'text' },
      { header: 'Ofertas Rechazadas', key: 'registros', type: 'unit' },
      { header: 'Monto', key: 'monto', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listServicesNotContracted, title, 'Servicios no Contratados (Ofertas Rechazadas)', 'servicios_no_contratados_ofertas');
  }

  // ==================== SERVICIOS NO CONTRATADOS EN CONCURSOS ====================
  onSubmitServicesNotContractedContests(): void {
    if (this.reportServicesNotContractedContests.invalid) { return; }
    const v = this.reportServicesNotContractedContests.value;
    this.reportsService.getServicesNotContracted(v.start_date, v.end_date, 'concursos').subscribe(list => {
      this.listServicesNotContractedContests = list;
    });
  }

  onClearServicesNotContractedContests(): void {
    this.reportServicesNotContractedContests.reset();
    this.listServicesNotContractedContests = [];
  }

  exportServicesNotContractedContests(format: string): void {
    if (!this.listServicesNotContractedContests || this.listServicesNotContractedContests.length === 0) { return; }
    const v = this.reportServicesNotContractedContests.value;
    const title = `Servicios no Contratados en Concursos ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Id Servicio', key: 'id_SERVICE', type: 'int' },
      { header: 'Servicio', key: 'servicio', type: 'text' },
      { header: 'Concursos sin Adjudicar', key: 'registros', type: 'unit' },
      { header: 'Monto', key: 'monto', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listServicesNotContractedContests, title, 'Servicios no Contratados (Concursos sin Adjudicar)', 'servicios_no_contratados_concursos');
  }

  // ==================== OFERTAS POR RANGO DE MONTOS ====================
  onSubmitOffersByMountRange(): void {
    if (this.reportOffersByMountRange.invalid) { return; }
    const v = this.reportOffersByMountRange.value;
    this.reportsService.getOffersByMountRange(v.min_amount, v.max_amount, v.start_date, v.end_date).subscribe(list => {
      this.listOffersByMountRange = list.filter(x => (x.origen || '').toUpperCase() === 'OFERTA');
    });
  }

  onClearOffersByMountRange(): void {
    this.reportOffersByMountRange.reset();
    this.listOffersByMountRange = [];
  }

  exportOffersByMountRange(format: string): void {
    if (!this.listOffersByMountRange || this.listOffersByMountRange.length === 0) { return; }
    const v = this.reportOffersByMountRange.value;
    const title = `Ofertas por Rango de Montos ${v.min_amount} - ${v.max_amount}`;
    const defs: ColDef[] = [
{ header: 'Id Oferta', key: 'id_REGISTRO', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Clasificación', key: 'tipo', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersByMountRange, title, 'Ofertas por Rango de Montos', 'ofertas_por_rango');
  }

  // ==================== CONCURSOS POR RANGO DE MONTOS ====================
  onSubmitContestsByMountRange(): void {
    if (this.reportContestsByMountRange.invalid) { return; }
    const v = this.reportContestsByMountRange.value;
    this.reportsService.getOffersByMountRange(v.min_amount, v.max_amount, v.start_date, v.end_date).subscribe(list => {
      this.listContestsByMountRange = list.filter(x => (x.origen || '').toUpperCase() === 'CONCURSO');
    });
  }

  onClearContestsByMountRange(): void {
    this.reportContestsByMountRange.reset();
    this.listContestsByMountRange = [];
  }

  exportContestsByMountRange(format: string): void {
    if (!this.listContestsByMountRange || this.listContestsByMountRange.length === 0) { return; }
    const v = this.reportContestsByMountRange.value;
    const title = `Concursos por Rango de Montos ${v.min_amount} - ${v.max_amount}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_REGISTRO', type: 'int' },
      { header: 'Institución', key: 'cliente', type: 'text' },
      { header: 'Ganador', key: 'tipo', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listContestsByMountRange, title, 'Concursos por Rango de Montos', 'concursos_por_rango');
  }

  // ==================== PARTICIPACIONES EN CONCURSOS ====================
  onSubmitOffersContestParticipation(): void {
    if (this.reportOffersContestParticipation.invalid) { return; }
    const v = this.reportOffersContestParticipation.value;
    this.reportsService.getOffersContestParticipation(v.id_bidder, v.start_date, v.end_date).subscribe(list => {
      this.listOffersContestParticipation = list;
    });
  }

  onClearOffersContestParticipation(): void {
    this.reportOffersContestParticipation.reset();
    this.listOffersContestParticipation = [];
  }

  exportOffersContestParticipation(format: string): void {
    if (!this.listOffersContestParticipation || this.listOffersContestParticipation.length === 0) { return; }
    const bidder = this.bidderList.find((b: any) => b.id_bidder === this.reportOffersContestParticipation.value.id_bidder);
    const title = `Participaciones en Concursos - ${bidder?.name ?? ''}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Presupuesto', key: 'presupuesto', type: 'money' },
      { header: 'Monto Ofertado', key: 'monto_OFERTADO', type: 'money' },
      { header: 'Resultado', key: 'resultado', type: 'text' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersContestParticipation, title, 'Participaciones en Concursos', 'participaciones_en_concursos');
  }

  // ==================== COMPETIDORES EN CONCURSOS ====================
  onSubmitBiddersByContest(): void {
    if (this.reportBiddersByContest.invalid) { return; }
    const v = this.reportBiddersByContest.value;
    this.reportsService.getBiddersByContest(v.min_mount, v.max_mount, v.start_date, v.end_date).subscribe(list => {
      this.listBiddersByContest = list;
    });
  }

  onClearBiddersByContest(): void {
    this.reportBiddersByContest.reset();
    this.listBiddersByContest = [];
  }

  exportBiddersByContest(format: string): void {
    if (!this.listBiddersByContest || this.listBiddersByContest.length === 0) { return; }
    const title = `Competidores en Concursos ${this.reportBiddersByContest.value.min_mount} - ${this.reportBiddersByContest.value.max_mount}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Presupuesto', key: 'presupuesto', type: 'money' },
      { header: 'Competidor', key: 'competidor', type: 'text' },
      { header: 'Monto Ofertado', key: 'monto_OFERTADO', type: 'money' },
      { header: 'Resultado', key: 'resultado', type: 'text' }
    ];
    this.exportReportRows(format, defs, this.listBiddersByContest, title, 'Competidores en Concursos', 'competidores_en_concursos');
  }

  // ==================== HISTORIAL DE OFERTAS DEL CLIENTE ====================
  onSubmitClientHistory(): void {
    if (this.reportClientHistory.invalid) { return; }
    const v = this.reportClientHistory.value;
    this.reportsService.getClientHistory(v.id_client, v.start_date, v.end_date).subscribe(list => {
      this.listClientHistoryOffers = list.filter(x => (x.origen || '').toUpperCase() === 'OFERTA');
    });
  }

  onClearClientHistory(): void {
    this.reportClientHistory.reset();
    this.listClientHistoryOffers = [];
  }

  exportClientHistory(format: string): void {
    if (!this.listClientHistoryOffers || this.listClientHistoryOffers.length === 0) { return; }
    const client = this.clientList.find((c: any) => c.id_client === this.reportClientHistory.value.id_client);
    const title = `Historial de Ofertas del Cliente - ${client?.name ?? ''}`;
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_REGISTRO', type: 'int' },
      { header: 'Clasificación', key: 'detalle', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listClientHistoryOffers, title, 'Historial de Ofertas', 'historial_de_ofertas');
  }

  // ==================== HISTORIAL DE CONCURSOS DEL CLIENTE ====================
  onSubmitClientHistoryContests(): void {
    if (this.reportClientHistoryContests.invalid) { return; }
    const v = this.reportClientHistoryContests.value;
    this.reportsService.getClientHistory(v.id_client, v.start_date, v.end_date).subscribe(list => {
      this.listClientHistoryContests = list.filter(x => (x.origen || '').toUpperCase() === 'CONCURSO');
    });
  }

  onClearClientHistoryContests(): void {
    this.reportClientHistoryContests.reset();
    this.listClientHistoryContests = [];
  }

  exportClientHistoryContests(format: string): void {
    if (!this.listClientHistoryContests || this.listClientHistoryContests.length === 0) { return; }
    const client = this.clientList.find((c: any) => c.id_client === this.reportClientHistoryContests.value.id_client);
    const title = `Historial de Concursos del Cliente - ${client?.name ?? ''}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_REGISTRO', type: 'int' },
      { header: 'Procedimiento', key: 'detalle', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Monto', key: 'monto', type: 'money' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listClientHistoryContests, title, 'Historial de Concursos', 'historial_de_concursos');
  }

  // ==================== ESTADÍSTICAS MENSUALES ====================
  onSubmitMonthlyStats(): void {
    if (this.reportMonthlyStats.invalid) { return; }
    const v = this.reportMonthlyStats.value;
    this.reportsService.getMonthlyStats(v.year).subscribe(list => {
      this.listMonthlyStats = list;
    });
  }

  onClearMonthlyStats(): void {
    this.reportMonthlyStats.reset();
    this.listMonthlyStats = [];
  }

  exportMonthlyStats(format: string): void {
    if (!this.listMonthlyStats || this.listMonthlyStats.length === 0) { return; }
    const v = this.reportMonthlyStats.value;
    const title = `Estadísticas Mensuales ${v.year}`;
    const defs: ColDef[] = [
      { header: 'Mes', key: 'nombre_MES', type: 'text' },
      { header: 'Unidades', key: 'unidades', type: 'unit' },
      { header: 'Total Despachado', key: 'total_DESPACHADO', type: 'money' },
      { header: 'Total Aprobado', key: 'total_APROBADO', type: 'money' },
      { header: 'Total Rechazado', key: 'total_RECHAZADO', type: 'money' },
      { header: 'Total Calientes', key: 'total_CALIENTES', type: 'money' },
      { header: 'Total Pendientes', key: 'total_PENDIENTES', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listMonthlyStats, title, 'Estadísticas Mensuales', 'estadisticas_mensuales');
  }

  // ==================== DETALLE MENSUAL ====================
  onSubmitMonthlyDetail(): void {
    if (this.reportMonthlyDetail.invalid) { return; }
    const v = this.reportMonthlyDetail.value;
    this.reportsService.getMonthlyDetail(v.start_date, v.end_date).subscribe(list => {
      this.listMonthlyDetail = list;
    });
  }

  onClearMonthlyDetail(): void {
    this.reportMonthlyDetail.reset();
    this.listMonthlyDetail = [];
  }

  exportMonthlyDetail(format: string): void {
    if (!this.listMonthlyDetail || this.listMonthlyDetail.length === 0) { return; }
    const v = this.reportMonthlyDetail.value;
    const title = `Ofertas por Rango de Fechas ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_OFFER', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Honorarios', key: 'honorarios', type: 'money' },
      { header: 'Clasificación', key: 'tipo', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Período', key: 'period', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Fecha', key: 'fecha', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listMonthlyDetail, title, 'Detalle Mensual', 'detalle_mensual');
  }

  // ==================== OFERTAS POR ESTADO ====================
  onSubmitOffersByState(): void {
    if (this.reportOffersByState.invalid) { return; }
    const v = this.reportOffersByState.value;
    this.reportsService.getOffersByState(v.estado, v.start_date, v.end_date).subscribe(list => {
      this.listOffersByState = list;
    });
  }

  onClearOffersByState(): void {
    this.reportOffersByState.reset();
    this.listOffersByState = [];
  }

  exportOffersByState(format: string): void {
    if (!this.listOffersByState || this.listOffersByState.length === 0) { return; }
    const estado = this.reportOffersByState.value.estado;
    const title = `Ofertas ${estado}`;
    const defs: ColDef[] = [
      { header: 'Id Oferta', key: 'id_OFFER', type: 'int' },
      { header: 'Cliente', key: 'cliente', type: 'text' },
      { header: 'Clasificación', key: 'clasificacion', type: 'text' },
      { header: 'Estado', key: 'estado', type: 'text' },
      { header: 'Honorarios', key: 'honorarios', type: 'money' },
      { header: 'Período', key: 'period', type: 'text' },
      { header: 'Firma', key: 'socio_NAME', type: 'text' },
      { header: 'Fecha', key: 'date_ENTRY', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listOffersByState, title, 'Ofertas por Estado', 'ofertas_por_estado');
  }

  // ==================== CONCURSOS POR ESTADO ====================
  onSubmitContestsByState(): void {
    if (this.reportContestsByState.invalid) { return; }
    const v = this.reportContestsByState.value;
    this.reportsService.getContestsByState(v.estado, v.start_date, v.end_date).subscribe(list => {
      this.listContestsByState = list;
    });
  }

  onClearContestsByState(): void {
    this.reportContestsByState.reset();
    this.listContestsByState = [];
  }

  exportContestsByState(format: string): void {
    if (!this.listContestsByState || this.listContestsByState.length === 0) { return; }
    const estado = this.reportContestsByState.value.estado;
    const title = `Concursos ${estado}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Tipo', key: 'contest_TYPE', type: 'text' },
      { header: 'Origen', key: 'publication', type: 'text' },
      { header: 'Presupuesto', key: 'budget', type: 'money' },
      { header: 'Ganador', key: 'ganador', type: 'text' },
      { header: 'Año', key: 'contest_YEAR', type: 'int' },
      { header: 'Fecha de Adjudicación', key: 'award_DATE', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listContestsByState, title, 'Concursos por Estado', 'concursos_por_estado');
  }

  // ==================== ESTADÍSTICAS MENSUALES DE CONCURSOS ====================
  onSubmitContestMonthlyStats(): void {
    if (this.reportContestMonthlyStats.invalid) { return; }
    const v = this.reportContestMonthlyStats.value;
    this.reportsService.getContestMonthlyStats(v.year).subscribe(list => {
      this.listContestMonthlyStats = list;
    });
  }

  onClearContestMonthlyStats(): void {
    this.reportContestMonthlyStats.reset();
    this.listContestMonthlyStats = [];
  }

  exportContestMonthlyStats(format: string): void {
    if (!this.listContestMonthlyStats || this.listContestMonthlyStats.length === 0) { return; }
    const v = this.reportContestMonthlyStats.value;
    const title = `Estadísticas Mensuales de Concursos ${v.year}`;
    const defs: ColDef[] = [
      { header: 'Mes', key: 'nombre_MES', type: 'text' },
      { header: 'Unidades', key: 'unidades', type: 'unit' },
      { header: 'Total Presupuesto', key: 'total_PRESUPUESTO', type: 'money' },
      { header: 'Adjudicado', key: 'total_ADJUDICADO', type: 'money' },
      { header: 'Sin Adjudicar', key: 'total_SIN_ADJUDICAR', type: 'money' },
      { header: 'Ganados', key: 'ganados', type: 'unit' }
    ];
    this.exportReportRows(format, defs, this.listContestMonthlyStats, title, 'Estadísticas Mensuales de Concursos', 'estadisticas_mensuales_concursos');
  }

  // ==================== DETALLE MENSUAL DE CONCURSOS ====================
  onSubmitContestMonthlyDetail(): void {
    if (this.reportContestMonthlyDetail.invalid) { return; }
    const v = this.reportContestMonthlyDetail.value;
    this.reportsService.getContestMonthlyDetail(v.start_date, v.end_date).subscribe(list => {
      this.listContestMonthlyDetail = list;
    });
  }

  onClearContestMonthlyDetail(): void {
    this.reportContestMonthlyDetail.reset();
    this.listContestMonthlyDetail = [];
  }

  exportContestMonthlyDetail(format: string): void {
    if (!this.listContestMonthlyDetail || this.listContestMonthlyDetail.length === 0) { return; }
    const v = this.reportContestMonthlyDetail.value;
    const title = `Concursos por Rango de Fechas ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Id Concurso', key: 'id_CONTEST', type: 'int' },
      { header: 'Procedimiento', key: 'procedure_NUMBER', type: 'text' },
      { header: 'Institución', key: 'institucion', type: 'text' },
      { header: 'Tipo', key: 'contest_TYPE', type: 'text' },
      { header: 'Presupuesto', key: 'budget', type: 'money' },
      { header: 'Ganador', key: 'ganador', type: 'text' },
      { header: 'Fecha de Adjudicación', key: 'award_DATE', type: 'date' }
    ];
    this.exportReportRows(format, defs, this.listContestMonthlyDetail, title, 'Detalle Mensual de Concursos', 'detalle_mensual_concursos');
  }

  // ==================== ESTADÍSTICAS DE OFERTAS POR SECTOR ====================
  onSubmitOfferStatsBySector(): void {
    if (this.reportOfferStatsBySector.invalid) { return; }
    const v = this.reportOfferStatsBySector.value;
    this.reportsService.getOfferStatsBySector(v.start_date, v.end_date).subscribe(list => {
      this.listOfferStatsBySector = list;
    });
  }

  onClearOfferStatsBySector(): void {
    this.reportOfferStatsBySector.reset();
    this.listOfferStatsBySector = [];
  }

  exportOfferStatsBySector(format: string): void {
    if (!this.listOfferStatsBySector || this.listOfferStatsBySector.length === 0) { return; }
    const v = this.reportOfferStatsBySector.value;
    const title = `Estadísticas por Sector (Ofertas) ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Sector', key: 'sector', type: 'text' },
      { header: 'Unidades', key: 'unidades', type: 'unit' },
      { header: 'Total Honorarios', key: 'total_HONORARIOS', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listOfferStatsBySector, title, 'Estadísticas por Sector (Ofertas)', 'estadisticas_por_sector_ofertas');
  }

  // ==================== ESTADÍSTICAS DE CONCURSOS POR SECTOR ====================
  onSubmitContestStatsBySector(): void {
    if (this.reportContestStatsBySector.invalid) { return; }
    const v = this.reportContestStatsBySector.value;
    this.reportsService.getContestStatsBySector(v.start_date, v.end_date).subscribe(list => {
      this.listContestStatsBySector = list;
    });
  }

  onClearContestStatsBySector(): void {
    this.reportContestStatsBySector.reset();
    this.listContestStatsBySector = [];
  }

  exportContestStatsBySector(format: string): void {
    if (!this.listContestStatsBySector || this.listContestStatsBySector.length === 0) { return; }
    const v = this.reportContestStatsBySector.value;
    const title = `Estadísticas por Sector (Concursos) ${this.formatDate(v.start_date)} al ${this.formatDate(v.end_date)}`;
    const defs: ColDef[] = [
      { header: 'Sector', key: 'sector', type: 'text' },
      { header: 'Unidades', key: 'unidades', type: 'unit' },
      { header: 'Total Presupuesto', key: 'total_PRESUPUESTO', type: 'money' }
    ];
    this.exportReportRows(format, defs, this.listContestStatsBySector, title, 'Estadísticas por Sector (Concursos)', 'estadisticas_por_sector_concursos');
  }

  private formatDate(value: any): string {
    if (!value) { return ''; }
    const dt = new Date(value);
    if (isNaN(dt.getTime())) { return String(value); }
    const y = dt.getFullYear();
    const m = String(dt.getMonth() + 1).padStart(2, '0');
    const d = String(dt.getDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
  }

  // ==================== EXPORTACIÓN GENÉRICA ====================
  private exportReportRows(format: string, defs: ColDef[], source: any[], title: string, subtitle: string, fileName: string): void {
    const moneyHeaders = defs.filter(d => d.type === 'money').map(d => d.header);
    const totals = this.computeTotals(defs, source);
    if (format === 'PDF') {
      const pdfRows = source.map(item => {
        const row: any = {};
        defs.forEach(d => {
          let v = item[d.key];
          if (d.type === 'date') v = this.formatDate(v);
          if (d.type === 'money') v = this.formatMoney(v);
          row[d.header] = v;
        });
        return row;
      });
      this.appendTotalsRow(pdfRows, defs, totals, this.formatMoney);
      const chartImage = this.buildPieChart(defs, source, title);
      this.exportPdfHojas(pdfRows, title, subtitle, chartImage, totals, defs, source.length);
    } else {
      const excelRows = source.map(item => {
        const row: any = {};
        defs.forEach(d => {
          let v = item[d.key];
          if (d.type === 'date') v = this.formatDate(v);
          row[d.header] = v;
        });
        return row;
      });
      this.appendTotalsRow(excelRows, defs, totals, (v: any) => v);
      this.exportExcel(excelRows, moneyHeaders, fileName, title);
    }
  }

  private computeTotals(defs: ColDef[], source: any[]): any {
    const totals: any = {};
    defs.forEach((d: ColDef) => {
      if (d.type === 'money' || d.type === 'unit') {
        totals[d.header] = source.reduce((acc, item) => {
          const v = Number(item[d.key]);
          return acc + (isNaN(v) ? 0 : v);
        }, 0);
      }
    });
    return totals;
  }

  private appendTotalsRow(rows: any[], defs: ColDef[], totals: any, formatMoneyFn: (v: any) => any): void {
    if (rows.length === 0) { return; }
    const totalRow: any = {};
    defs.forEach((d: ColDef) => {
      totalRow[d.header] = '';
    });
    totalRow[defs[0].header] = 'TOTAL';
    let hasUnit = false;
    defs.forEach((d: ColDef) => {
      if (d.type === 'money') {
        totalRow[d.header] = formatMoneyFn(totals[d.header]);
      } else if (d.type === 'unit') {
        hasUnit = true;
        totalRow[d.header] = totals[d.header];
      }
    });
    if (!hasUnit && defs.length > 1 && defs[1].type !== 'money') {
      totalRow[defs[1].header] = rows.length;
    }
    rows.push(totalRow);
  }

  private buildPieChart(defs: ColDef[], source: any[], title: string): string | null {
    if (typeof document === 'undefined' || source.length === 0) { return null; }
    const valueDef = defs.find(d => d.type === 'money') || defs.find(d => d.type === 'unit');
    if (!valueDef) { return null; }
    const labelDef = defs.find(d => d.type === 'text') || defs[0];

    const raw = source
      .map(item => {
        const rawLabel = item[labelDef.key];
        let label = (rawLabel === null || rawLabel === undefined) ? '' : String(rawLabel);
        if (label.length > 20) { label = label.slice(0, 19) + '…'; }
        return { label, value: Number(item[valueDef.key]) || 0 };
      })
      .filter(s => s.value !== 0);
    if (raw.length === 0) { return null; }

    const MAX = 10;
    let series = raw;
    if (raw.length > MAX) {
      const top = raw.slice(0, MAX - 1);
      const rest = raw.slice(MAX - 1).reduce((acc, s) => acc + s.value, 0);
      series = [...top, { label: 'Otros', value: rest }];
    }
    const total = series.reduce((acc, s) => acc + s.value, 0);
    if (total <= 0) { return null; }

    const colors = ['#1677ff', '#52c41a', '#faad14', '#f5222d', '#722ed1', '#13c2c2', '#eb2f96', '#fa8c16', '#2f54eb', '#a0d911', '#8c8c8c', '#595959'];
    const fmt = (v: number) => valueDef.type === 'money' ? this.formatMoney(v) : String(Math.round(v));

    const W = 1000, H = 430;
    const canvas = document.createElement('canvas');
    canvas.width = W;
    canvas.height = H;
    const ctx = canvas.getContext('2d');
    if (!ctx) { return null; }

    ctx.fillStyle = '#ffffff';
    ctx.fillRect(0, 0, W, H);

    ctx.fillStyle = '#262626';
    ctx.font = 'bold 20px Arial';
    ctx.textAlign = 'center';
    ctx.fillText(`Gráfico: ${title}`, W / 2, 30);

    const cx = 300, cy = 240, r = 150;
    let start = -Math.PI / 2;
    series.forEach((s, i) => {
      const angle = (s.value / total) * Math.PI * 2;
      const end = start + angle;
      ctx.beginPath();
      ctx.moveTo(cx, cy);
      ctx.arc(cx, cy, r, start, end);
      ctx.closePath();
      ctx.fillStyle = colors[i % colors.length];
      ctx.fill();
      ctx.strokeStyle = '#ffffff';
      ctx.lineWidth = 2;
      ctx.stroke();

      const pct = (s.value / total) * 100;
      if (angle > 0.22) {
        const mid = start + angle / 2;
        const tx = cx + Math.cos(mid) * r * 0.62;
        const ty = cy + Math.sin(mid) * r * 0.62;
        ctx.fillStyle = '#ffffff';
        ctx.font = 'bold 13px Arial';
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        ctx.fillText(`${pct.toFixed(1)}%`, tx, ty);
      }
      start = end;
    });

    const lx = 560, ly = 90, rowH = 30;
    ctx.textBaseline = 'middle';
    series.forEach((s, i) => {
      const y = ly + i * rowH;
      ctx.fillStyle = colors[i % colors.length];
      ctx.fillRect(lx, y - 9, 18, 18);
      const pct = (s.value / total * 100).toFixed(1);
      ctx.fillStyle = '#262626';
      ctx.font = '13px Arial';
      ctx.textAlign = 'left';
      ctx.fillText(s.label, lx + 28, y);
      ctx.textAlign = 'right';
      ctx.font = 'bold 13px Arial';
      ctx.fillStyle = '#595959';
      ctx.fillText(`${fmt(s.value)} (${pct}%)`, W - 30, y);
    });

    return canvas.toDataURL('image/png');
  }

  private formatMoney(v: any): string {
    if (v === null || v === undefined) return '';
    const n = Number(v);
    if (isNaN(n)) return String(v);
    return n.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  private exportExcel(list: any[], moneyHeaders: string[], fileName: string, title: string): void {
    const ws = XLSX.utils.json_to_sheet(list);
    ws['!cols'] = this.autoWidthsExcel(list);
    if (list.length) {
      const keys = Object.keys(list[0]);
      moneyHeaders.forEach(h => {
        const i = keys.indexOf(h);
        if (i < 0) return;
        const col = XLSX.utils.encode_col(i);
        for (let r = 1; r <= list.length; r++) {
          const cell = ws[col + r];
          if (cell && typeof cell.v === 'number') cell.z = '#,##0.00';
        }
      });
    }
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, title.slice(0, 31));
    XLSX.writeFile(wb, `${fileName}.xlsx`);
    this.log('Generación Reporte Excel ' + fileName);
  }

  private autoWidthsExcel(list: any[]): any[] {
    if (!list.length) return [];
    const keys = Object.keys(list[0]);
    return keys.map(key => {
      const maxLen = Math.max(this.maxSegLen(key), ...list.map(item => {
        const v = item[key];
        return (v === null || v === undefined) ? 0 : String(v).length;
      }));
      return { wch: Math.max(10, maxLen + 2) };
    });
  }

  private exportPdfHojas(
    list: any[],
    title: string,
    subtitle: string,
    chartImage: string | null = null,
    totals?: any,
    defs?: ColDef[],
    count?: number
  ): void {
    const keys = list.length ? Object.keys(list[0]) : [];
    const widths = this.autoWidths(list, keys);
    const leftPad = 10;
    const content: any[] = [
      { image: headerImageBase64, width: 600, alignment: 'center' },
      { text: title, style: 'title', alignment: 'center', margin: [0, 10, 0, 5] },
      { text: subtitle, alignment: 'center', margin: [0, 0, 0, 15] }
    ];
    if (chartImage) {
      content.push({ image: chartImage, width: 620, alignment: 'center', margin: [0, 0, 0, 15] });
    }
    if (defs && totals && count !== undefined) {
      const summaryLines: any[] = [];
      summaryLines.push({ text: `Cantidad de registros: ${count}`, bold: true, margin: [10, 0, 0, 4] });
      defs.forEach((d: ColDef) => {
        if (d.type === 'money' && totals[d.header] !== undefined && totals[d.header] !== null) {
          summaryLines.push({ text: `Total ${d.header}: ${this.formatMoney(totals[d.header])}`, margin: [10, 0, 0, 2] });
        } else if (d.type === 'unit' && totals[d.header] !== undefined && totals[d.header] !== null) {
          summaryLines.push({ text: `Total ${d.header}: ${totals[d.header]}`, margin: [10, 0, 0, 2] });
        }
      });
      if (summaryLines.length > 0) {
        content.push(...summaryLines, { text: '', margin: [0, 0, 0, 10] });
      }
    }
    content.push(
        {
          table: {
            headerRows: 1,
            keepWithHeaderRows: true,
            widths,
            body: list.length
              ? [
                  keys,
                  ...list.map(item => keys.map(key => {
                    const v = (item[key] === null || item[key] === undefined) ? '' : item[key];
                    return typeof v === 'string' ? this.wrapLong(v) : v;
                  }))
                ]
              : []
          },
          margin: [leftPad, 0, leftPad, 0],
          layout: {
            hLineWidth: () => 0.5,
            vLineWidth: () => 0.5,
            hLineColor: () => '#999',
            vLineColor: () => '#999',
            paddingLeft: () => 4,
            paddingRight: () => 4,
            paddingTop: () => 3,
            paddingBottom: () => 3,
            fillColor: (rowIndex: any) => (rowIndex === 0 ? '#f0f0f0' : null)
          }
        },
        { text: `Fecha de generación: ${new Date().toLocaleString()}`, alignment: 'right', margin: [0, 20, 0, 0], fontSize: 8 }
    );
    const docDefinition: any = {
      pageSize: 'LETTER',
      pageOrientation: 'landscape',
      pageMargins: [30, 30, 30, 30],
      defaultStyle: { fontSize: 8 },
      content,
      styles: {
        title: { fontSize: 16, bold: true },
        tableHeader: { bold: true, fillColor: '#f0f0f0' }
      }
    };
    pdfMake.createPdf(docDefinition).download(`${subtitle.replace(/\s+/g, '_')}.pdf`);
    this.log('Generación Reporte PDF ' + subtitle);
  }

  private wrapLong(text: any): string {
    if (text === null || text === undefined) { return ''; }
    const s = String(text);
    if (s.length <= 10 || /\s/.test(s)) { return s; }
    if (/^\d[\d.,]*$/.test(s)) { return s; }
    return s.replace(/(.{8})/g, '$1\n');
  }

  private maxSegLen(text: any): number {
    if (text === null || text === undefined) { return 0; }
    const words = String(text).split(/\s+/);
    return words.reduce((m, w) => Math.max(m, w.length), 0);
  }

  private autoWidths(list: any[], keys: string[]): (string | number)[] {
    if (!keys.length) { return ['*']; }
    const cps = 5.5;
    const widths = keys.map(key => {
      const maxLen = Math.max(this.maxSegLen(key), ...list.map(item => {
        const v = item[key];
        return (v === null || v === undefined) ? 0 : this.maxSegLen(this.wrapLong(String(v)));
      }));
      return Math.max(30, Math.ceil(maxLen * cps) + 10);
    });
    const total = widths.reduce((a, b) => a + b, 0);
    return widths.map(w => (w / total * 100).toFixed(2) + '%');
  }

  private log(description: string): void {
    this.logService.insertLogsAsync({
      description,
      user: this.user,
      date: new Date().toISOString()
    }).subscribe();
  }
}
