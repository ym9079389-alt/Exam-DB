use UniversityResearchSystem

-- Q01
Select *
From Researcher r
Left Join WorksOn w On r.Id = w.ResearcherId
Left Join ResearchProject p On w.ProjectId = p.Id;

-- Q02
Select RP.Id, RP.Title, r.FirstName, r.MiddleName, r.LastName, r.Email
From ResearchProject RP
Join Researcher r On RP.LeaderId = r.Id
Where Exists(Select 1 From Funds f Where f.ProjectId = RP.Id)

-- Q03
select *
From Researcher r
Cross join Publication P
-- The Result will be huge, it slows down the server and clogs the network

-- Q04
Select r.FirstName + ' ' + r.LastName AS Supervisor,
       r2.FirstName  + ' ' + r2.LastName  AS Supervised, 
       s.SupervisionStartDate, s.Role
From Supervises s
join Researcher r On s.SupervisorId = r.Id
join Researcher r2  On S.SupervisedId = r2.Id

-- Q05
Select R.Id, R.FirstName, R.LastName
From Researcher R
Where Exists (SELECT 1 FROM Publishes pb WHERE pb.ResearcherId = r.Id)
And Not Exists (Select 1
                From WorksOn W
                join ResearchProject Rp On Rp.Id = w.ProjectId
                Where w.ResearcherId = R.Id And Rp.Status = 'Active')

-- Q06
Select TOP (5) With Ties Id, Title, CitationCount
From Publication
Order By CitationCount Desc

-- Q07
With Numbered As(
    Select *, ROW_NUMBER() Over(Order By LastName, Id) As RowNum
    From Researcher
    )
Select *
From Numbered
Where RowNum Between 11 And 20

-- Q08
--Yes,
--Both queries return the same first 3 researchers.
--But they are not the same in general, because they have different features.

-- Q09
Select *, Row_Number() Over(Order By r.DateOfBirth) As sIndex
From Researcher r

-- Q10
Select Title, Type, CitationCount, Rank() Over(Partition By Type Order By CitationCount Desc)
From Publication

-- Q11
Select *, DENSE_RANK() Over(Partition By Status Order By Budget Desc) As Ord,
          RANK()       Over (Partition By Status Order By Budget Desc) As Rank
From ResearchProject
      
-- Q12
Select R.Id, R.FirstName, Count(P.PublicationId),
                          Ntile(4) Over(Order By Count(P.PublicationId) Desc)
From Researcher R
Left Join Publishes P On P.ResearcherId = R.Id
Group By R.Id, R.FirstName

-- Q13
FROM  يعرف الجدول اي هيشتغل عليه
WHERE يفلتر الصفوف
GROUP BY بجمع الصفوف
HAVING يفلتر المجموعات
ORDER BY يرتب الصفوف
TOP / OFFSET-FETCH يحدد عدد صفوف معين
SELECT يعرض الصفوف

-- Q14
SELECT ResearcherId, COUNT(*) as ProjectCount 
FROM WorksOn  
--WHERE ProjectCount > 2
GROUP BY ResearcherId 
Having COUNT(*) > 2

-- Q15
Select CONCAT_WS(' ', FirstName, MiddleName, LastName) As FullName,
       LOWER(Email) AS Email,
       DATEDIFF(YEAR, DateOfBirth, GETDATE()) As Age
From Researcher

-- Q16
Select Id, Title, DATEDIFF(DAY, StartDate, ISNULL(EndDate, GetDate())) As Date,
                  YEAR(StartDate) As YearOfStart, 
                  MONTH(StartDate) As MonthOfStart
From ResearchProject

-- Q17
Select Id, FirstName, LastName, Email
From Researcher
Where Email Like '%@university.edu'

-- Q18
Select Id, FirstName, ISNULL(MiddleName, 'N/A') AS MiddleName,
       LastName, Email, DateOfBirth, Building,
       ISNULL(RoomNumber , 'N/A') AS RoomNumber
FRom Researcher;

-- Q19
Select Id, Title,
           Case
               When Budget < 50000 Then 'Small'
               When Budget <= 150000 Then 'Medium'
               Else 'Large'
           End As BudgetCategory
From ResearchProject

-- Q20
Select r.Id,
       CONCAT_WS(' ', r.FirstName, r.MiddleName, r.LastName) AS FullName,
       SUM(p.Budget) As TotalBudget
From Researcher r
JOIN ResearchProject p On p.LeaderId = r.Id
Group By r.Id, r.FirstName, r.MiddleName, r.LastName

-- Q21
Select Building, Count(*) As Count
From Researcher
Group By Building
Having Count(*) > 3

-- Q22
Select Type, AVG(CitationCount) As AVGCitation,
             Sum(CitationCount) As SumCitation,
             Count(*) As Count
From Publication
Group By Type
Having AVG(CitationCount) < 50

-- Q23
Select ResearcherId, COUNT(*) As ProjectCount, SUM(HoursPerWeek) As TotalHours
From WorksOn
Group By ResearcherId
Having COUNT(*) > 2 And SUM(HoursPerWeek) > 60

-- Q24
Select Id, Title, Budget
From ResearchProject
Where Budget > (Select AVG(Budget) From ResearchProject);

-- Q25
Select Id, Building, Cnt
From (
    Select r.Id, r.Building,
           COUNT(pb.PublicationId) As Cnt,
           AVG(COUNT(pb.PublicationId)) Over (Partition By r.Building) As BuildingAvg
    From Researcher r
    LEFT JOIN Publishes pb On pb.ResearcherId = r.Id
    Group By r.Id, r.Building
) t
Where Cnt > BuildingAvg

-- Q26
Select r.Id, r.FirstName, r.LastName
From Researcher r
Where EXISTS(Select 1 From Supervises s Where s.SupervisorId = r.Id)

-- Q27
Select p.Id, p.Title, (Select COUNT(*) From WorksOn w Where w.ProjectId = p.Id) As ResCount
From ResearchProject p

-- Q28
Select MAX(Budget) As SecondHighestBudget
From ResearchProject
Where Budget < (Select MAX(Budget) From ResearchProject)

-- Q29
Select Email As [Contact Information] From Researcher
Union
Select AgencyName From ProjectFundingAgency

-- Q30
Select r.Id, r.FirstName, r.LastName
From Researcher r
Where Exists(Select 1 From WorksOn w Where w.ResearcherId = r.Id)
And Not Exists(Select 1 From Publishes p Where p.ResearcherId = r.Id);

-- Q31
Go
Create Function fn_ProjectActiveDays (@ProjectId VarChar(10))
Returns Int
As
Begin
    Declare @Days Int
    Select @Days = DATEDIFF(DAY, StartDate, ISNULL(EndDate, GETDATE()))
    From ResearchProject
    Where Id = @ProjectId
    Return @Days
End
Go
Select Id, dbo.fn_ProjectActiveDays(Id)
From ResearchProject

-- Q32
Create Or Alter Function fn_ResearcherProjects (@ResearcherId VarChar(20))
Returns Table
As
Return
(
    Select p.Title, w.Role, w.HoursPerWeek
    From WorksOn w
    JOIN ResearchProject p On p.Id = w.ProjectId
    Where w.ResearcherId = @ResearcherId
)
Go
Select * From dbo.fn_ResearcherProjects('R001');

-- Q33
Go
Create Function fn_ResearcherStats (@ResearcherId VarChar(20))
Returns @Result Table
(
    TotalProjects              int, TotalPublications          Int,
    TotalHoursPerWeek          int, AvgCitationsPerPublication int
)
As
Begin
    Declare @Projects Int, @Hours int, @Pubs int, @AvgCit int

    Select @Projects = COUNT(*),
           @Hours    = SUM(HoursPerWeek)
    From WorksOn
    Where ResearcherId = @ResearcherId

    Select @Pubs   = COUNT(*),
           @AvgCit = ISNULL(AVG(CAST(p.CitationCount AS DECIMAL(10,2))), 0)
    From Publishes pb
    JOin Publication p On p.Id = pb.PublicationId
    Where pb.ResearcherId = @ResearcherId

    Insert Into @Result
    Values (@Projects, @Pubs, @Hours, @AvgCit)

    Return
End
Go

Select * From dbo.fn_ResearcherStats('R001')

-- Q34
Create NonClustered Index IX_ResearchProject_Status_StartDate
On dbo.ResearchProject (Status, StartDate)

-- Q35
--A clustered index stores the table rows themselves in sorted order.
--A non-clustered index is a separate structure that points to the rows.

--How many clustered indexes? One per table.

-- Q36
Create NonClustered Index IX_Researcher_Email_Covering
On dbo.Researcher (Email)
Include (FirstName, LastName);

-- Q37
Create Or Alter View Vw_ActiveProjectSummary
As
    Select p.Title, p.LeaderId, R.FirstName, 
                    Count(w.ResearcherId) As Members,
                    Sum(w.HoursPerWeek) As  HoursPerWeek,
                    p.Budget
    From ResearchProject p
    Join Researcher R On p.LeaderId = r.Id
    Left Join dbo.WorksOn w On w.ProjectId = p.Id
    Where p.Status = 'Active'
    Group By p.Id, p.LeaderId, p.Title, r.FirstName,  p.Budget

Select * From Vw_ActiveProjectSummary

-- Q38
Go
Create Or Alter View Vw_ResearcherPublicationStats
With Schemabinding
As
Select r.Id As ResearcherId,
       r.FirstName + ' ' + r.LastName AS FullName,
       COUNT_BIG(*) AS PublicationCount
From dbo.Researcher r
Join dbo.Publishes pb On pb.ResearcherId = r.Id
Group By r.Id, r.FirstName, r.LastName

-- Q39
--Requirements: `WITH SCHEMABINDING`,
--two-part table names, a unique clustered index,`COUNT_BIG(*)` if there is `GROUP BY`

--Restrictions: No outer joins, `DISTINCT`, `TOP`, `UNION`, subqueries, or `GETDATE()`.

--Benefit:The result is stored, so heavy queries run much faster.

--When to use it: When the query is heavy and frequent, and the data is read more than it changes.

-- Q40
Go
Create Or Alter Proc Sp_AddResearcherToProject
    @ResearcherId  VarChar(20), @ProjectId VarChar(10), @JoinDate Date, @Role VarChar(50), @HoursPerWeek int
As
Begin
        If NOT EXISTS (Select 1 From Researcher Where Id = @ResearcherId)
           OR NOT EXISTS (Select 1 From ResearchProject Where Id = @ProjectId)
            Return -1

        IF EXISTS (Select 1 From WorksOn
                   Where ResearcherId = @ResearcherId AND ProjectId = @ProjectId)
            Return -1;

        Insert Into WorksOn (ResearcherId, ProjectId, JoinDate, Role, HoursPerWeek)
        Values (@ResearcherId, @ProjectId, @JoinDate, @Role, @HoursPerWeek)

        Return 0
End

Declare @rc int
Exec @rc = Sp_AddResearcherToProject 1, 'R099', '2026-01-01', 'Member', 10
Select @rc As ReturnCode

-- Q41
Go
Create Proc Sp_UpdateProjectStatus @ProjectId VarChar(10)
As
Begin
    If NOT EXISTS (Select 1 From ResearchProject
                    Where Id = @ProjectId AND Status = 'Pending')
        THROW 50001, 'Project not found or its status is not Pending.', 1

    IF NOT EXISTS (Select 1 From WorksOn Where ProjectId = @ProjectId)
        THROW 50002, 'Project has no researchers assigned.', 1

    IF NOT EXISTS (Select 1 From Funds Where ProjectId = @ProjectId)
        THROW 50003, 'Project has no funding source.', 1

    Update ResearchProject
    SET Status = 'Active'
    Where Id = @ProjectId AND Status = 'Pending'
END
GO

Exec Sp_UpdateProjectStatus 'P001';

-- Q42
GO
Create Proc Sp_GetResearcherStats
    @ResearcherId VarChar(20), @TotalProjects INT Output,
    @TotalPublications int Output, @TotalWeeklyHours int Output
As
Begin
    Select @TotalProjects = COUNT(*),
           @TotalWeeklyHours = ISNULL(SUM(HoursPerWeek), 0)
    From WorksOn
    Where ResearcherId = @ResearcherId

    Select @TotalPublications = COUNT(*)
    From Publishes
    Where ResearcherId = @ResearcherId
End

-- Q43
GO
Create Trigger Trg_WorksOn_MaxFiveProjects
On WorksOn
After Insert
As
Begin
    If EXISTS (Select 1
               From WorksOn W
               Where W.ResearcherId IN (Select ResearcherId From inserted)
               Group By W.ResearcherId
               Having COUNT(*) > 5)
        Throw 50010, 'A researcher cannot be assigned to more than 5 projects.', 1
End

-- Q44
Go
Create Or Alter Trigger Trg_ResearchProject_AutoComplete
On ResearchProject
After Insert, Update
As
Begin
    Update P
    Set Status = 'Completed'
    From ResearchProject P
    Join inserted I On I.Id = P.Id
    Where I.EndDate IS NOT NULL
      AND I.EndDate < GETDATE()
      AND P.Status <> 'Completed'
End

-- Q45
GO
Create Table GrantsAudit
(
    AuditId int Primary Key,
    GrantId int,
    OldAmount Decimal(18,2),
    NewAmount Decimal(18,2),
    ModifiedBy VarChar(128),
    ModifiedDate DateTime
)
GO
Create Or Alter Trigger Trg_GrantsAudit
On Grants
After Update
As
Begin
    Insert Into GrantsAudit (GrantId, OldAmount, NewAmount, ModifiedBy, ModifiedDate)
    Select I.Id, D.Amount, I.Amount,SYSTEM_USER, GETDATE()
    From inserted I
    Join deleted D On D.Id = I.Id
    Where I.Amount != D.Amount
End

-- Q46
GO
Begin Try
    Begin Transaction

    Insert Into ResearchProject (Id, Title, StartDate, Budget, Status, LeaderId)
    Values ('P100', 'New AI Project', '2026-12-05', 200000, 'Pending', 1)

    Insert Into WorksOn (ResearcherId, ProjectId, JoinDate, Role, HoursPerWeek)
    Values (1, 'P100', '2026-12-05', 'Leader', 20)

    Insert Into Funds (GrantId, ProjectId, AllocationAmount, AllocationDate)
    Values (1, 'P100', 100000, '2026-12-05')

    Commit Transaction
    Print 'Transaction completed successfully'
End Try
Begin Catch
    If @@TRANCOUNT > 0
        Rollback Transaction

    Select ERROR_MESSAGE()
End Catch

-- Q47
--Atomicity: All steps succeed or none do.
--Consistency: Data stays valid.
--Isolation: Concurrent transactions don't affect each other.
--Durability: Committed data is saved permanently.

-- Q48
--Which is better? Usually the same. SQL Server turns both into the same plan.
--`EXISTS` (Query B) is slightly safer because it stops at the first match and handles `NULL` correctly.

--Factors: indexes , statistics, table sizes, `NULL` values.

-- Q49
--Index on ResearchProject (Status, StartDate DESC):
Create NonClustered Index IX_Project_Status_StartDate
On ResearchProject (Status, StartDate Desc)
Include (Title)

--Index on WorksOn (ProjectId): 
Create NonClustered Index IX_WorksOn_ProjectId
On WorksOn (ProjectId)
Include (ResearcherId)
;
--Query rewrite:
Select p.Title, r.FirstName, r.LastName
from ResearchProject p
Join WorksOn w On p.Id = w.ProjectId
Join Researcher r On w.ResearcherId = r.Id
Where p.Status = 'Active'
Order By p.StartDate Desc

-- Q50
Go
Create Proc Sp_GetTopCitedPublications @Top int = 10
As
Begin
    Select Top (@Top) p.Id, p.Title, p.CitationCount
    FROM dbo.Publication p
    Left Join dbo.PublicationAuthor pa ON pa.PublicationId = p.Id
    Group By p.Id, p.Title, p.CitationCount
    Order By p.CitationCount Desc
END

--It is easy to maintain, accepts a parameter for the number of rows
--An index on Publication(CitationCount DESC) makes it fast